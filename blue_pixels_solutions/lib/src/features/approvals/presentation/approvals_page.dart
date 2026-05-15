import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_colors.dart';
import '../../../ui/widgets/app_card.dart';
import '../data/approvals_api.dart';

enum ApprovalStatusFilter { all, pending, actionable }

class ApprovalsPage extends StatefulWidget {
  const ApprovalsPage({super.key});

  @override
  State<ApprovalsPage> createState() => _ApprovalsPageState();
}

class _ApprovalsPageState extends State<ApprovalsPage> {
  static const int _pageSize = 25;

  final _api = const ApprovalsApi();
  final _searchCtrl = TextEditingController();
  final _scrollController = ScrollController();

  bool _loading = false;
  bool _loadingMore = false;
  String? _error;
  List<FinanceApprovalItem> _items = const [];

  bool _fromServerQueue = false;
  int _totalCount = 0;
  String? _moduleFilter;
  final Set<String> _knownModuleTypes = {};

  ApprovalStatusFilter _status = ApprovalStatusFilter.all;
  DateTimeRange? _dateRange;
  bool _showFilters = true;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _load(reset: true);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    if (_loading || _loadingMore) return;
    if (_items.isEmpty) return;
    if (_items.length >= _totalCount && _totalCount > 0) return;
    final pos = _scrollController.position;
    if (pos.pixels >= pos.maxScrollExtent - 320) {
      _loadMore();
    }
  }

  Future<void> _load({bool reset = true}) async {
    if (!reset) return;
    if (_loading) return;
    setState(() {
      _loading = true;
      _error = null;
      _knownModuleTypes.clear();
    });
    try {
      final session = await ApprovalsApi.readSession();
      final res = await _api.fetchPendingApprovalsPage(
        token: session.token,
        companyId: session.companyId,
        branchId: session.branchId,
        userId: session.userId,
        searchTerm: _searchCtrl.text,
        documentTypes: _moduleFilter == null ? null : [_moduleFilter!],
        skip: 0,
        take: _pageSize,
      );
      if (!mounted) return;
      setState(() {
        _items = res.items;
        _totalCount = res.totalCount;
        _fromServerQueue = res.fromServerQueue;
        for (final i in res.items) {
          _knownModuleTypes.add(i.documentType);
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _loadMore() async {
    if (_loading || _loadingMore) return;
    if (_items.isEmpty) return;
    if (_items.length >= _totalCount && _totalCount > 0) return;
    setState(() => _loadingMore = true);
    try {
      final session = await ApprovalsApi.readSession();
      final res = await _api.fetchPendingApprovalsPage(
        token: session.token,
        companyId: session.companyId,
        branchId: session.branchId,
        userId: session.userId,
        searchTerm: _searchCtrl.text,
        documentTypes: _moduleFilter == null ? null : [_moduleFilter!],
        skip: _items.length,
        take: _pageSize,
      );
      if (!mounted) return;
      setState(() {
        _items = [..._items, ...res.items];
        _totalCount = res.totalCount;
        _fromServerQueue = res.fromServerQueue;
        for (final i in res.items) {
          _knownModuleTypes.add(i.documentType);
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  List<FinanceApprovalItem> get _filtered {
    Iterable<FinanceApprovalItem> res = _items;
    if (_status == ApprovalStatusFilter.pending) {
      res = res.where((item) => !item.isFinal);
    } else if (_status == ApprovalStatusFilter.actionable) {
      res = res.where((item) => item.actions.isNotEmpty);
    }
    if (_dateRange != null) {
      final start = DateTime(
        _dateRange!.start.year,
        _dateRange!.start.month,
        _dateRange!.start.day,
      );
      final end = DateTime(
        _dateRange!.end.year,
        _dateRange!.end.month,
        _dateRange!.end.day,
        23,
        59,
        59,
      );
      res = res.where((item) {
        final dt = _itemDate(item);
        if (dt == null) return true;
        return !dt.isBefore(start) && !dt.isAfter(end);
      });
    }
    final q = _searchCtrl.text.trim().toLowerCase();
    if (q.isNotEmpty) {
      res = res.where((item) {
        return item.title.toLowerCase().contains(q) ||
            item.subtitle.toLowerCase().contains(q) ||
            item.transaction.values.any((v) => '$v'.toLowerCase().contains(q));
      });
    }
    return res.toList();
  }

  DateTime? _itemDate(FinanceApprovalItem item) {
    for (final key in const [
      'VoucherDate',
      'InvoiceDate',
      'PaymentDate',
      'DocDate',
      'PostingDate',
      'CreatedOn',
    ]) {
      final value =
          item.transaction[key] ??
          item.transaction[key[0].toLowerCase() + key.substring(1)];
      if (value == null) continue;
      final parsed = DateTime.tryParse('$value');
      if (parsed != null) return parsed;
    }
    return null;
  }

  Color _stateColor(FinanceApprovalItem item) {
    final raw = item.stateLabel.toLowerCase();
    if (raw.contains('reject') || raw.contains('cancel')) {
      return AppColors.warningAmber;
    }
    if (raw.contains('approve') || raw.contains('post')) {
      return AppColors.successGreen;
    }
    return item.actions.isEmpty ? AppColors.mutedText : AppColors.primaryBlue;
  }

  Future<void> _pickDateRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 1),
      initialDateRange: _dateRange,
      helpText: 'Filter by transaction date',
    );
    if (!mounted) return;
    if (picked != null) setState(() => _dateRange = picked);
  }

  void _clearFilters() {
    setState(() {
      _status = ApprovalStatusFilter.all;
      _dateRange = null;
      _searchCtrl.clear();
      _moduleFilter = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;
    return Scaffold(
      backgroundColor: AppColors.surfaceWhite,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.primaryDark,
        title: const Text('Approvals'),
        actions: [
          IconButton(
            onPressed: _loading ? null : () => _load(reset: true),
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Reload',
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
              child: Column(
                children: [
                  AppCard(
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _searchCtrl,
                                textInputAction: TextInputAction.search,
                                onSubmitted: (_) => _load(reset: true),
                                decoration: InputDecoration(
                                  prefixIcon: const Icon(Icons.search_rounded),
                                  hintText:
                                      'Search approvals, transaction no, amount...',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  isDense: true,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            IconButton(
                              onPressed: () =>
                                  setState(() => _showFilters = !_showFilters),
                              icon: Icon(
                                _showFilters
                                    ? Icons.tune_rounded
                                    : Icons.tune_outlined,
                              ),
                              tooltip: 'Filters',
                            ),
                          ],
                        ),
                        if (_showFilters) ...[
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child:
                                    DropdownButtonFormField<
                                      ApprovalStatusFilter
                                    >(
                                      initialValue: _status,
                                      decoration: InputDecoration(
                                        labelText: 'Status',
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            14,
                                          ),
                                        ),
                                        isDense: true,
                                      ),
                                      items: const [
                                        DropdownMenuItem(
                                          value: ApprovalStatusFilter.all,
                                          child: Text('All'),
                                        ),
                                        DropdownMenuItem(
                                          value: ApprovalStatusFilter.pending,
                                          child: Text('Pending'),
                                        ),
                                        DropdownMenuItem(
                                          value:
                                              ApprovalStatusFilter.actionable,
                                          child: Text('Actionable'),
                                        ),
                                      ],
                                      onChanged: (v) => setState(
                                        () => _status =
                                            v ?? ApprovalStatusFilter.all,
                                      ),
                                    ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: InkWell(
                                  onTap: _pickDateRange,
                                  borderRadius: BorderRadius.circular(14),
                                  child: InputDecorator(
                                    decoration: InputDecoration(
                                      labelText: 'Date range',
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      isDense: true,
                                    ),
                                    child: Text(
                                      _dateRange == null
                                          ? 'Any'
                                          : '${_dateRange!.start.toString().split(' ').first} -> ${_dateRange!.end.toString().split(' ').first}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: _clearFilters,
                                  icon: const Icon(Icons.clear_rounded),
                                  label: const Text('Clear'),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: _loading ? null : () => _load(reset: true),
                                  icon: const Icon(Icons.filter_alt_rounded),
                                  label: const Text('Apply'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primaryBlue,
                                    foregroundColor: AppColors.cardBackground,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 10),
                    AppCard(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.error_outline,
                            color: AppColors.warningAmber,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _error!,
                              style: const TextStyle(
                                color: AppColors.primaryDark,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (_knownModuleTypes.isNotEmpty) ...[
              const SizedBox(height: 6),
              SizedBox(
                height: 42,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: const Text('All'),
                        selected: _moduleFilter == null,
                        onSelected: (_) {
                          if (_moduleFilter == null) return;
                          setState(() => _moduleFilter = null);
                          _load(reset: true);
                        },
                      ),
                    ),
                    ...(_knownModuleTypes.toList()..sort()).map(
                      (dt) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(
                            dt,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          selected: _moduleFilter == dt,
                          onSelected: (sel) {
                            if (!sel) return;
                            setState(() => _moduleFilter = dt);
                            _load(reset: true);
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            Expanded(
              child: Column(
                children: [
                  Expanded(
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        RefreshIndicator(
                          onRefresh: () => _load(reset: true),
                          child: filtered.isEmpty && !_loading
                              ? ListView(
                                  controller: _scrollController,
                                  physics: const AlwaysScrollableScrollPhysics(),
                                  padding: const EdgeInsets.fromLTRB(
                                    16,
                                    48,
                                    16,
                                    16,
                                  ),
                                  children: const [
                                    Center(
                                      child: Text(
                                        'No approvals found.',
                                        style: TextStyle(
                                          color: AppColors.mutedText,
                                        ),
                                      ),
                                    ),
                                  ],
                                )
                              : ListView.separated(
                                  controller: _scrollController,
                                  physics: const AlwaysScrollableScrollPhysics(),
                                  padding: const EdgeInsets.fromLTRB(
                                    16,
                                    0,
                                    16,
                                    16,
                                  ),
                                  itemCount: filtered.length,
                                  separatorBuilder: (context, index) =>
                                      const SizedBox(height: 10),
                                  itemBuilder: (context, index) {
                                    final item = filtered[index];
                                    final color = _stateColor(item);
                                    return AppCard(
                                      padding: const EdgeInsets.fromLTRB(
                                        12,
                                        12,
                                        12,
                                        12,
                                      ),
                                      child: InkWell(
                                        borderRadius: BorderRadius.circular(12),
                                        onTap: () async {
                                          await showModalBottomSheet<void>(
                                            context: context,
                                            showDragHandle: true,
                                            isScrollControlled: true,
                                            builder: (_) => _ApprovalDetailSheet(
                                              item: item,
                                              onChanged: () async =>
                                                  _load(reset: true),
                                            ),
                                          );
                                        },
                                        child: Row(
                                          children: [
                                            Container(
                                              width: 10,
                                              height: 58,
                                              decoration: BoxDecoration(
                                                color: color.withValues(
                                                  alpha: 0.9,
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(99),
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    item.title,
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: const TextStyle(
                                                      fontSize: 14,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: AppColors
                                                          .primaryDark,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 3),
                                                  Text(
                                                    item.subtitle,
                                                    maxLines: 2,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: const TextStyle(
                                                      fontSize: 12.5,
                                                      color: AppColors
                                                          .mutedText,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 7),
                                                  Wrap(
                                                    spacing: 8,
                                                    runSpacing: 6,
                                                    children: [
                                                      _MiniChip(
                                                        icon: Icons
                                                            .view_module_rounded,
                                                        label: item.documentType,
                                                      ),
                                                      _MiniChip(
                                                        icon:
                                                            Icons.route_rounded,
                                                        label: item.stateLabel,
                                                      ),
                                                      _MiniChip(
                                                        icon: Icons
                                                            .attach_file_rounded,
                                                        label:
                                                            '${item.attachmentCount}',
                                                      ),
                                                      _MiniChip(
                                                        icon: Icons
                                                            .touch_app_rounded,
                                                        label:
                                                            '${item.actions.length} actions',
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ),
                                            const SizedBox(width: 6),
                                            const Icon(
                                              Icons.chevron_right_rounded,
                                              color: AppColors.mutedText,
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                        ),
                        if (_loading && _items.isEmpty)
                          const CircularProgressIndicator(
                            color: AppColors.primaryBlue,
                          ),
                      ],
                    ),
                  ),
                  if (_loadingMore)
                    const LinearProgressIndicator(minHeight: 2),
                  if (_fromServerQueue && _totalCount > 0)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                      child: Text(
                        'Loaded ${_items.length} of $_totalCount (server queue).',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.mutedText,
                        ),
                      ),
                    )
                  else if (!_fromServerQueue && _totalCount > 0)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                      child: Text(
                        'Loaded ${_items.length} of $_totalCount (on-device aggregation).',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.mutedText,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ApprovalDetailSheet extends StatefulWidget {
  final FinanceApprovalItem item;
  final Future<void> Function() onChanged;

  const _ApprovalDetailSheet({required this.item, required this.onChanged});

  @override
  State<_ApprovalDetailSheet> createState() => _ApprovalDetailSheetState();
}

class _ApprovalDetailSheetState extends State<_ApprovalDetailSheet> {
  final _api = const ApprovalsApi();
  bool _loading = true;
  String? _error;
  List<Map<String, dynamic>> _history = const [];
  List<ApprovalAttachment> _attachments = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final id = widget.item.id;
    if (id == null) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final session = await ApprovalsApi.readSession();
      final results = await Future.wait<dynamic>([
        _api.fetchWorkflowHistory(
          token: session.token,
          documentType: widget.item.documentType,
          recordId: id,
        ),
        _api.fetchAttachments(
          token: session.token,
          sysModel: widget.item.documentType,
          sysId: id,
          companyId: session.companyId,
        ),
      ]);
      if (!mounted) return;
      setState(() {
        _history = results[0] as List<Map<String, dynamic>>;
        _attachments = results[1] as List<ApprovalAttachment>;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openAction(WorkflowApprovalAction action) async {
    final ok = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) =>
          _ApprovalActionSheet(item: widget.item, selectedAction: action),
    );
    if (ok == true) {
      await widget.onChanged();
      if (!mounted) return;
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final entries = widget.item.transaction.entries.toList()
      ..sort((a, b) => a.key.toLowerCase().compareTo(b.key.toLowerCase()));
    return SafeArea(
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.86,
        minChildSize: 0.45,
        maxChildSize: 0.96,
        builder: (context, controller) {
          return ListView(
            controller: controller,
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 18),
            children: [
              Text(
                widget.item.title,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primaryDark,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                widget.item.subtitle,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: AppColors.mutedText,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: widget.item.id == null
                          ? null
                          : () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => TransactionDetailPage(
                                    documentType: widget.item.documentType,
                                    recordId: widget.item.id!,
                                    title: widget.item.title,
                                  ),
                                ),
                              );
                            },
                      icon: const Icon(Icons.receipt_long_rounded),
                      label: const Text('View Transaction'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryBlue,
                        foregroundColor: AppColors.cardBackground,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  IconButton.outlined(
                    onPressed: _loading ? null : _load,
                    icon: const Icon(Icons.refresh_rounded),
                  ),
                ],
              ),
              if (_loading)
                const Padding(
                  padding: EdgeInsets.only(top: 10),
                  child: LinearProgressIndicator(),
                ),
              if (_error != null) ...[
                const SizedBox(height: 10),
                Text(
                  _error!,
                  style: const TextStyle(color: AppColors.warningAmber),
                ),
              ],
              const SizedBox(height: 14),
              const _SheetTitle('Workflow actions'),
              if (widget.item.actions.isEmpty)
                const Text(
                  'No workflow action is available for this state.',
                  style: TextStyle(color: AppColors.mutedText),
                )
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: widget.item.actions.map((action) {
                    final isReject = action.action.requiresRemarks;
                    return ElevatedButton.icon(
                      onPressed: () => _openAction(action),
                      icon: Icon(
                        isReject ? Icons.close_rounded : Icons.check_rounded,
                      ),
                      label: Text(
                        action.action.label.isEmpty
                            ? action.action.name
                            : action.action.label,
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isReject
                            ? AppColors.warningAmber
                            : AppColors.successGreen,
                        foregroundColor: AppColors.cardBackground,
                      ),
                    );
                  }).toList(),
                ),
              const SizedBox(height: 16),
              const _SheetTitle('Attachments'),
              if (_attachments.isEmpty)
                const Text(
                  'No attachments found.',
                  style: TextStyle(color: AppColors.mutedText),
                )
              else
                ..._attachments.map((a) => _AttachmentTile(attachment: a)),
              const SizedBox(height: 16),
              const _SheetTitle('Workflow history'),
              if (_history.isEmpty)
                const Text(
                  'No workflow history found.',
                  style: TextStyle(color: AppColors.mutedText),
                )
              else
                ..._history.map((h) => _HistoryTile(obj: h)),
              const SizedBox(height: 16),
              const _SheetTitle('Transaction summary'),
              ...entries
                  .take(18)
                  .map((e) => _KeyValueRow(label: e.key, value: '${e.value}')),
            ],
          );
        },
      ),
    );
  }
}

class _ApprovalActionSheet extends StatefulWidget {
  final FinanceApprovalItem item;
  final WorkflowApprovalAction selectedAction;

  const _ApprovalActionSheet({
    required this.item,
    required this.selectedAction,
  });

  @override
  State<_ApprovalActionSheet> createState() => _ApprovalActionSheetState();
}

class _ApprovalActionSheetState extends State<_ApprovalActionSheet> {
  final _remarksCtrl = TextEditingController();
  bool _loading = false;
  String? _err;
  final List<PickedApprovalFile> _files = [];

  @override
  void dispose() {
    _remarksCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickFiles() async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      withData: true,
      type: FileType.custom,
      allowedExtensions: const [
        'pdf',
        'png',
        'jpg',
        'jpeg',
        'doc',
        'docx',
        'xls',
        'xlsx',
        'txt',
      ],
    );
    if (result == null) return;
    final files = result.files.where((f) => f.bytes != null).map((f) {
      return PickedApprovalFile(
        name: f.name,
        size: f.size,
        bytes: f.bytes!,
        mimeType: null,
      );
    }).toList();
    setState(() => _files.addAll(files));
  }

  Future<void> _submit() async {
    final remarks = _remarksCtrl.text.trim();
    if (widget.selectedAction.action.requiresRemarks && remarks.isEmpty) {
      setState(() => _err = 'Remarks are required for this action.');
      return;
    }
    setState(() {
      _loading = true;
      _err = null;
    });
    try {
      final session = await ApprovalsApi.readSession();
      await const ApprovalsApi().submitWorkflowAction(
        token: session.token,
        companyId: session.companyId,
        branchId: session.branchId,
        userId: session.userId,
        item: widget.item,
        selectedAction: widget.selectedAction,
        remarks: remarks,
        files: _files,
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Workflow action submitted.')),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _err = '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final action = widget.selectedAction.action;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 10, 16, 16 + bottomInset),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              action.label.isEmpty ? action.name : action.label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.primaryDark,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _remarksCtrl,
              minLines: 2,
              maxLines: 4,
              decoration: InputDecoration(
                labelText: action.requiresRemarks
                    ? 'Remarks (required)'
                    : 'Remarks (optional)',
                errorText: _err,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: _loading ? null : _pickFiles,
              icon: const Icon(Icons.attach_file_rounded),
              label: Text(
                _files.isEmpty
                    ? 'Add attachments'
                    : 'Add more (${_files.length})',
              ),
            ),
            if (_files.isNotEmpty) ...[
              const SizedBox(height: 8),
              ..._files.map(
                (f) => ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.insert_drive_file_outlined),
                  title: Text(
                    f.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text('${f.size} bytes'),
                  trailing: IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: _loading
                        ? null
                        : () => setState(() => _files.remove(f)),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: _loading ? null : _submit,
              icon: const Icon(Icons.send_rounded),
              label: const Text('Submit'),
              style: ElevatedButton.styleFrom(
                backgroundColor: action.requiresRemarks
                    ? AppColors.warningAmber
                    : AppColors.successGreen,
                foregroundColor: AppColors.cardBackground,
              ),
            ),
            const SizedBox(height: 8),
            if (_loading) const LinearProgressIndicator(),
          ],
        ),
      ),
    );
  }
}

class TransactionDetailPage extends StatefulWidget {
  final String documentType;
  final int recordId;
  final String title;

  const TransactionDetailPage({
    super.key,
    required this.documentType,
    required this.recordId,
    required this.title,
  });

  @override
  State<TransactionDetailPage> createState() => _TransactionDetailPageState();
}

class _TransactionDetailPageState extends State<TransactionDetailPage> {
  late Future<TransactionDetail> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<TransactionDetail> _load() async {
    final session = await ApprovalsApi.readSession();
    return const ApprovalsApi().fetchTransactionDetail(
      token: session.token,
      documentType: widget.documentType,
      recordId: widget.recordId,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceWhite,
      appBar: AppBar(
        title: Text(widget.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        foregroundColor: AppColors.primaryDark,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: FutureBuilder<TransactionDetail>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primaryBlue),
            );
          }
          if (snap.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  '${snap.error}',
                  style: const TextStyle(color: AppColors.warningAmber),
                ),
              ),
            );
          }
          final detail = snap.data!;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
            children: [
              _EndpointCard(
                label: 'Transaction source',
                value: detail.sourcePath,
              ),
              const SizedBox(height: 12),
              AppCard(
                padding: const EdgeInsets.all(14),
                child: SelectableText(
                  const JsonEncoder.withIndent(
                    '  ',
                  ).convert(detail.transaction),
                ),
              ),
              if (detail.accounting != null) ...[
                const SizedBox(height: 12),
                _EndpointCard(
                  label: 'Accounting source',
                  value: detail.accountingPath ?? '',
                ),
                const SizedBox(height: 12),
                AppCard(
                  padding: const EdgeInsets.all(14),
                  child: SelectableText(
                    const JsonEncoder.withIndent(
                      '  ',
                    ).convert(detail.accounting),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _AttachmentTile extends StatelessWidget {
  final ApprovalAttachment attachment;
  const _AttachmentTile({required this.attachment});

  @override
  Widget build(BuildContext context) {
    final url = attachment.url;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Icon(
        Icons.attach_file_rounded,
        color: AppColors.primaryBlue,
      ),
      title: Text(
        attachment.fileName ?? attachment.name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        [
          attachment.mimeType,
          attachment.fileSize == null ? null : '${attachment.fileSize} bytes',
        ].whereType<String>().join(' - '),
      ),
      trailing: url == null || url.trim().isEmpty
          ? null
          : const Icon(Icons.open_in_new_rounded),
      onTap: url == null || url.trim().isEmpty
          ? null
          : () async {
              final uri = Uri.tryParse(url.trim());
              if (uri != null) {
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              }
            },
    );
  }
}

class _HistoryTile extends StatelessWidget {
  final Map<String, dynamic> obj;
  const _HistoryTile({required this.obj});

  @override
  Widget build(BuildContext context) {
    final action = '${obj['Action'] ?? obj['action'] ?? 'Workflow action'}';
    final remarks = '${obj['Remarks'] ?? obj['remarks'] ?? ''}'.trim();
    final from = '${obj['FromState'] ?? obj['fromState'] ?? ''}'.trim();
    final to = '${obj['ToState'] ?? obj['toState'] ?? ''}'.trim();
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.history_rounded, color: AppColors.primaryBlue),
      title: Text(
        action,
        style: const TextStyle(
          fontWeight: FontWeight.w700,
          color: AppColors.primaryDark,
        ),
      ),
      subtitle: Text(
        [
          if (from.isNotEmpty || to.isNotEmpty) '$from -> $to',
          if (remarks.isNotEmpty) remarks,
        ].join('\n'),
      ),
    );
  }
}

class _KeyValueRow extends StatelessWidget {
  final String label;
  final String value;
  const _KeyValueRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12.5,
                color: AppColors.mutedText,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 12.5,
                color: AppColors.primaryDark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _MiniChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: AppColors.mutedText),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.mutedText,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _SheetTitle extends StatelessWidget {
  final String title;
  const _SheetTitle(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w800,
          color: AppColors.primaryDark,
        ),
      ),
    );
  }
}

class _EndpointCard extends StatelessWidget {
  final String label;
  final String value;
  const _EndpointCard({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.mutedText,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 12.5,
              color: AppColors.primaryDark,
            ),
          ),
        ],
      ),
    );
  }
}
