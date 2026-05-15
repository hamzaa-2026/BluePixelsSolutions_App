import 'dart:convert';
import 'dart:typed_data';

import '../../../core/config/app_config.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_response.dart';
import '../../../core/storage/app_storage.dart';

class WorkflowState {
  final int id;
  final int? docStatus;
  final int? globalStateId;
  final String name;
  final String? updateField;
  final String? updateValue;
  final bool isStart;
  final bool isEnd;

  const WorkflowState({
    required this.id,
    required this.name,
    this.docStatus,
    this.globalStateId,
    this.updateField,
    this.updateValue,
    this.isStart = false,
    this.isEnd = false,
  });

  factory WorkflowState.fromJson(
    Map<String, dynamic> json,
    Map<int, String> globalNames,
  ) {
    final globalStateId = _intValue(
      json['GlobalStateId'] ?? json['globalStateId'],
    );
    return WorkflowState(
      id: _intValue(json['Id'] ?? json['id']) ?? 0,
      docStatus: _intValue(json['DocStatus'] ?? json['docStatus']),
      globalStateId: globalStateId,
      name:
          globalNames[globalStateId] ??
          '${json['StateName'] ?? json['stateName'] ?? json['UpdateValue'] ?? json['updateValue'] ?? ''}'
              .trim(),
      updateField: _stringValue(json['UpdateField'] ?? json['updateField']),
      updateValue: _stringValue(json['UpdateValue'] ?? json['updateValue']),
      isStart: _boolValue(json['IsStartState'] ?? json['isStartState']),
      isEnd: _boolValue(json['IsEndState'] ?? json['isEndState']),
    );
  }
}

class WorkflowTransition {
  final int id;
  final int fromStateId;
  final int toStateId;
  final int actionId;

  const WorkflowTransition({
    required this.id,
    required this.fromStateId,
    required this.toStateId,
    required this.actionId,
  });

  factory WorkflowTransition.fromJson(Map<String, dynamic> json) {
    return WorkflowTransition(
      id: _intValue(json['Id'] ?? json['id']) ?? 0,
      fromStateId: _intValue(json['FromStateId'] ?? json['fromStateId']) ?? 0,
      toStateId: _intValue(json['ToStateId'] ?? json['toStateId']) ?? 0,
      actionId: _intValue(json['ActionId'] ?? json['actionId']) ?? 0,
    );
  }
}

class WorkflowAction {
  final int id;
  final String name;
  final String label;
  final String? color;

  const WorkflowAction({
    required this.id,
    required this.name,
    required this.label,
    this.color,
  });

  factory WorkflowAction.fromJson(Map<String, dynamic> json) {
    final name = '${json['Name'] ?? json['name'] ?? ''}'.trim();
    final label = '${json['Label'] ?? json['label'] ?? name}'.trim();
    return WorkflowAction(
      id: _intValue(json['Id'] ?? json['id']) ?? 0,
      name: name,
      label: label.isEmpty ? name : label,
      color: _stringValue(json['Color'] ?? json['color']),
    );
  }

  bool get requiresRemarks {
    final raw = '$name $label'.toLowerCase();
    return raw.contains('reject') ||
        raw.contains('decline') ||
        raw.contains('return');
  }
}

class WorkflowApprovalAction {
  final WorkflowTransition transition;
  final WorkflowAction action;
  final WorkflowState? toState;

  const WorkflowApprovalAction({
    required this.transition,
    required this.action,
    required this.toState,
  });
}

class WorkflowDefinition {
  final int id;
  final String name;
  final String documentType;
  final String documentName;
  final String? workflowStateField;
  final bool isActive;
  final List<WorkflowState> states;
  final List<WorkflowTransition> transitions;

  const WorkflowDefinition({
    required this.id,
    required this.name,
    required this.documentType,
    required this.documentName,
    required this.isActive,
    required this.states,
    required this.transitions,
    this.workflowStateField,
  });

  factory WorkflowDefinition.fromJson(
    Map<String, dynamic> json,
    Map<int, String> globalNames,
  ) {
    final rawStates = _decodeArray(
      json['States'] ??
          json['states'] ??
          json['WorkflowStateData'] ??
          json['workflowStateData'],
    );
    final rawTransitions = _decodeArray(
      json['Transitions'] ??
          json['transitions'] ??
          json['WorkflowTransitionData'] ??
          json['workflowTransitionData'],
    );
    return WorkflowDefinition(
      id: _intValue(json['Id'] ?? json['id']) ?? 0,
      name: '${json['Name'] ?? json['name'] ?? ''}'.trim(),
      documentType: '${json['DocumentType'] ?? json['documentType'] ?? ''}'
          .trim(),
      documentName: '${json['DocumentName'] ?? json['documentName'] ?? ''}'
          .trim(),
      workflowStateField: _stringValue(
        json['WorkflowStateField'] ?? json['workflowStateField'],
      ),
      isActive: _boolValue(
        json['IsActive'] ??
            json['isActive'] ??
            json['Status'] ??
            json['status'],
      ),
      states: rawStates
          .map((e) => WorkflowState.fromJson(e, globalNames))
          .where((e) => e.id > 0)
          .toList(),
      transitions: rawTransitions
          .map(WorkflowTransition.fromJson)
          .where((e) => e.id > 0)
          .toList(),
    );
  }

  WorkflowState? startState() {
    for (final state in states) {
      if (state.isStart) return state;
    }
    return states.isEmpty ? null : states.first;
  }

  WorkflowState? stateById(int id) {
    for (final state in states) {
      if (state.id == id) return state;
    }
    return null;
  }

  WorkflowState? detectState(Map<String, dynamic> transaction) {
    final field = workflowStateField?.trim();
    if (field != null && field.isNotEmpty) {
      final value = _readCaseInsensitive(transaction, field);
      final found = _matchState(value);
      if (found != null) return found;
    }
    for (final key in const [
      'WorkflowStateId',
      'StateId',
      'DocStatus',
      'State',
      'Status',
      'BudgetStatus',
    ]) {
      final found = _matchState(_readCaseInsensitive(transaction, key));
      if (found != null) return found;
    }
    return startState();
  }

  WorkflowState? _matchState(dynamic value) {
    if (value == null) return null;
    final asInt = _intValue(value);
    if (asInt != null) {
      for (final state in states) {
        if (state.id == asInt ||
            state.docStatus == asInt ||
            state.globalStateId == asInt) {
          return state;
        }
      }
    }
    final raw = '$value'.trim().toLowerCase();
    if (raw.isEmpty) return null;
    for (final state in states) {
      if (state.name.toLowerCase() == raw ||
          (state.updateValue ?? '').toLowerCase() == raw) {
        return state;
      }
    }
    return null;
  }
}

class ApprovalAttachment {
  final int? id;
  final String name;
  final String? url;
  final String? fileName;
  final String? mimeType;
  final int? fileSize;
  final Map<String, dynamic> raw;

  const ApprovalAttachment({
    required this.name,
    required this.raw,
    this.id,
    this.url,
    this.fileName,
    this.mimeType,
    this.fileSize,
  });

  factory ApprovalAttachment.fromJson(Map<String, dynamic> json) {
    final fileName = _stringValue(
      json['FileName'] ??
          json['fileName'] ??
          json['DatasFname'] ??
          json['datasFname'],
    );
    final name =
        _stringValue(json['Name'] ?? json['name'] ?? fileName) ?? 'Attachment';
    return ApprovalAttachment(
      id: _intValue(json['Id'] ?? json['id']),
      name: name,
      url: _stringValue(
        json['Url'] ??
            json['url'] ??
            json['AbsolutePath'] ??
            json['absolutePath'] ??
            json['DocumentPath'] ??
            json['documentPath'],
      ),
      fileName: fileName,
      mimeType: _stringValue(
        json['MimeType'] ?? json['mimeType'] ?? json['Type'] ?? json['type'],
      ),
      fileSize: _intValue(json['FileSize'] ?? json['fileSize']),
      raw: json,
    );
  }
}

class PickedApprovalFile {
  final String name;
  final String? mimeType;
  final int size;
  final Uint8List bytes;

  const PickedApprovalFile({
    required this.name,
    required this.size,
    required this.bytes,
    this.mimeType,
  });
}

class FinanceApprovalItem {
  final WorkflowDefinition workflow;
  final WorkflowState? currentState;
  final Map<String, dynamic> transaction;
  final List<WorkflowApprovalAction> actions;
  final int attachmentCount;
  /// True when this row was built from `POST /api/WorkflowAllocation/pending`.
  final bool fromServerQueue;

  const FinanceApprovalItem({
    required this.workflow,
    required this.transaction,
    required this.actions,
    this.currentState,
    this.attachmentCount = 0,
    this.fromServerQueue = false,
  });

  int? get id => _intValue(transaction['Id'] ?? transaction['id']);
  String get documentType => workflow.documentType;
  String get documentName => workflow.documentName.isEmpty
      ? workflow.documentType
      : workflow.documentName;
  String get stateLabel =>
      currentState?.name.isNotEmpty == true ? currentState!.name : 'Pending';

  String get title {
    for (final key in const [
      'Name',
      'name',
      'VoucherNo',
      'InvoiceNo',
      'BudgetNo',
      'PaymentNo',
      'RefNo',
      'Code',
    ]) {
      final value = _stringValue(transaction[key]);
      if (value != null && value.isNotEmpty) return value;
    }
    return id == null ? documentName : '$documentName #$id';
  }

  String get subtitle {
    final extra = _stringValue(
      transaction['_Subtitle'] ?? transaction['_subtitle'],
    );
    if (extra != null && extra.trim().isNotEmpty) {
      final parts = <String>[
        extra.trim(),
        if (amountLabel.isNotEmpty) amountLabel,
        if (dateLabel.isNotEmpty) dateLabel,
        stateLabel,
      ];
      return parts.where((e) => e.trim().isNotEmpty).join(' - ');
    }
    final parts = <String>[
      documentName,
      if (amountLabel.isNotEmpty) amountLabel,
      if (dateLabel.isNotEmpty) dateLabel,
      stateLabel,
    ];
    return parts.where((e) => e.trim().isNotEmpty).join(' - ');
  }

  String get amountLabel {
    for (final key in const [
      'TotalAmount',
      'Amount',
      'InvoiceAmount',
      'BaseAmount',
    ]) {
      final value =
          transaction[key] ??
          transaction[key[0].toLowerCase() + key.substring(1)];
      if (value != null && '$value'.trim().isNotEmpty) return '$value';
    }
    return '';
  }

  String get dateLabel {
    for (final key in const [
      'VoucherDate',
      'InvoiceDate',
      'PaymentDate',
      'DocDate',
      'CreatedOn',
      'PostingDate',
    ]) {
      final value =
          transaction[key] ??
          transaction[key[0].toLowerCase() + key.substring(1)];
      if (value != null && '$value'.trim().isNotEmpty) {
        return '$value'.split('T').first;
      }
    }
    return '';
  }

  bool get isFinal => currentState?.isEnd == true;
}

/// Paged result for [ApprovalsApi.fetchPendingApprovalsPage] or client fallback.
class PendingApprovalsResult {
  final List<FinanceApprovalItem> items;
  final int totalCount;
  final bool fromServerQueue;

  const PendingApprovalsResult({
    required this.items,
    required this.totalCount,
    required this.fromServerQueue,
  });
}

String _pickStr(Map<String, dynamic> row, List<String> keys) {
  for (final k in keys) {
    final v = _readCaseInsensitive(row, k);
    if (v != null && '$v'.trim().isNotEmpty) {
      return '$v'.trim();
    }
  }
  return '';
}

({List<Map<String, dynamic>> items, int totalCount})? parsePendingWorkflowQueuePage(
  dynamic decoded,
) {
  final obj = ApiResponse.unwrap(decoded);
  if (obj == null) {
    return null;
  }
  if (obj is List) {
    final items = obj
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
    return (items: items, totalCount: items.length);
  }
  if (obj is Map) {
    final m = Map<String, dynamic>.from(obj);
    final itemsRaw = m['Items'] ?? m['items'] ?? m['Data'] ?? m['data'];
    if (itemsRaw is! List) {
      return null;
    }
    final items = itemsRaw
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
    final total = _intValue(
          m['TotalCount'] ??
              m['totalCount'] ??
              m['Count'] ??
              m['count'] ??
              m['Total'] ??
              m['total'],
        ) ??
        items.length;
    return (items: items, totalCount: total);
  }
  return null;
}

/// Maps one row from `POST /api/WorkflowAllocation/pending` into [FinanceApprovalItem].
/// Exposed for unit tests.
FinanceApprovalItem financeApprovalItemFromPendingQueueRow(
  Map<String, dynamic> raw,
) {
  final row = Map<String, dynamic>.from(raw);
  final documentType = _pickStr(row, ['DocumentType', 'documentType']);
  final id =
      _intValue(
        _readCaseInsensitive(row, 'DocumentId') ??
            _readCaseInsensitive(row, 'documentId'),
      ) ??
      0;

  final title = _pickStr(row, ['Title', 'title', 'Name', 'name']);
  final subtitle = _pickStr(row, ['Subtitle', 'subtitle']);

  final summary = _readCaseInsensitive(row, 'TransactionSummary') ??
      _readCaseInsensitive(row, 'transactionSummary');
  final transaction = <String, dynamic>{
    'Id': id,
    if (title.isNotEmpty) 'Name': title,
    if (subtitle.isNotEmpty) '_Subtitle': subtitle,
  };
  if (summary is Map) {
    for (final e in Map<String, dynamic>.from(summary).entries) {
      transaction[e.key] = e.value;
    }
  }
  final updated = _pickStr(row, ['UpdatedOn', 'updatedOn', 'CreatedOn']);
  if (updated.isNotEmpty) {
    transaction.putIfAbsent('CreatedOn', () => updated);
  }

  Map<String, dynamic>? currentObj;
  final cur = _readCaseInsensitive(row, 'CurrentState') ??
      _readCaseInsensitive(row, 'currentState');
  if (cur is Map) {
    currentObj = Map<String, dynamic>.from(cur);
  }

  final currentStateId = currentObj != null
      ? _intValue(
          _readCaseInsensitive(currentObj, 'Id') ??
              _readCaseInsensitive(currentObj, 'id'),
        )
      : _intValue(
          _readCaseInsensitive(row, 'CurrentStateId') ??
              _readCaseInsensitive(row, 'currentStateId'),
        );

  final currentStateName = currentObj != null
      ? _pickStr(currentObj, ['Name', 'name', 'StateName', 'stateName'])
      : _pickStr(row, ['CurrentStateName', 'currentStateName']);

  final currentIsEnd = currentObj != null
      ? _boolValue(
          _readCaseInsensitive(currentObj, 'IsEndState') ??
              _readCaseInsensitive(currentObj, 'isEndState') ??
              _readCaseInsensitive(currentObj, 'IsEnd') ??
              _readCaseInsensitive(currentObj, 'isEnd'),
        )
      : _boolValue(
          _readCaseInsensitive(row, 'CurrentStateIsEnd') ??
              _readCaseInsensitive(row, 'currentStateIsEnd'),
        );

  final effectiveCurrentId =
      (currentStateId != null && currentStateId > 0) ? currentStateId : 1;

  final currentState = WorkflowState(
    id: effectiveCurrentId,
    name: currentStateName.isNotEmpty ? currentStateName : 'Pending',
    isEnd: currentIsEnd,
  );

  final actionsRaw = _readCaseInsensitive(row, 'AvailableActions') ??
      _readCaseInsensitive(row, 'availableActions');
  final transitions = <WorkflowTransition>[];
  final approvalActions = <WorkflowApprovalAction>[];
  final stateById = <int, WorkflowState>{
    if (currentState.id > 0) currentState.id: currentState,
  };

  if (actionsRaw is List) {
    var idx = 0;
    for (final a in actionsRaw.whereType<Map>()) {
      idx++;
      final am = Map<String, dynamic>.from(a);
      final actionId =
          _intValue(
            _readCaseInsensitive(am, 'ActionId') ??
                _readCaseInsensitive(am, 'actionId'),
          ) ??
          idx;
      final actionName = _pickStr(am, ['ActionName', 'actionName', 'Name', 'name']);
      final actionLabel = _pickStr(am, ['ActionLabel', 'actionLabel', 'Label', 'label']);
      final tid =
          _intValue(
            _readCaseInsensitive(am, 'TransitionId') ??
                _readCaseInsensitive(am, 'transitionId'),
          ) ??
          idx;
      final fromId =
          _intValue(
            _readCaseInsensitive(am, 'FromStateId') ??
                _readCaseInsensitive(am, 'fromStateId'),
          ) ??
          effectiveCurrentId;
      final toId =
          _intValue(
            _readCaseInsensitive(am, 'ToStateId') ??
                _readCaseInsensitive(am, 'toStateId'),
          ) ??
          0;
      final toName = _pickStr(am, ['ToStateName', 'toStateName', 'Name', 'name']);
      final wfAction = WorkflowAction(
        id: actionId,
        name: actionName.isNotEmpty ? actionName : 'Action',
        label: actionLabel.isNotEmpty ? actionLabel : actionName,
      );
      final toState = WorkflowState(
        id: toId > 0 ? toId : idx,
        name: toName.isNotEmpty ? toName : 'Next',
        isEnd: false,
      );
      if (toState.id > 0) {
        stateById[toState.id] = toState;
      }
      final transition = WorkflowTransition(
        id: tid,
        fromStateId: fromId,
        toStateId: toState.id,
        actionId: actionId,
      );
      transitions.add(transition);
      approvalActions.add(
        WorkflowApprovalAction(
          transition: transition,
          action: wfAction,
          toState: toState,
        ),
      );
    }
  }

  final workflowId =
      _intValue(
        _readCaseInsensitive(row, 'WorkflowId') ??
            _readCaseInsensitive(row, 'workflowId'),
      ) ??
      0;
  final workflowName = _pickStr(row, ['WorkflowName', 'workflowName']);
  final documentName = _pickStr(row, ['DocumentName', 'documentName']);

  final workflow = WorkflowDefinition(
    id: workflowId,
    name: workflowName.isNotEmpty ? workflowName : documentType,
    documentType: documentType.isNotEmpty ? documentType : 'Unknown',
    documentName: documentName.isNotEmpty ? documentName : documentType,
    isActive: true,
    states: stateById.values.toList(),
    transitions: transitions,
    workflowStateField: null,
  );

  final attachmentCount =
      _intValue(
        _readCaseInsensitive(row, 'AttachmentCount') ??
            _readCaseInsensitive(row, 'attachmentCount'),
      ) ??
      0;

  return FinanceApprovalItem(
    workflow: workflow,
    transaction: transaction,
    currentState: currentState,
    actions: approvalActions,
    attachmentCount: attachmentCount,
    fromServerQueue: true,
  );
}

class TransactionDetail {
  final Map<String, dynamic> transaction;
  final Map<String, dynamic>? accounting;
  final String sourcePath;
  final String? accountingPath;

  const TransactionDetail({
    required this.transaction,
    required this.sourcePath,
    this.accounting,
    this.accountingPath,
  });
}

class ApprovalsApi {
  const ApprovalsApi();

  /// Loads pending approvals from `POST /api/WorkflowAllocation/pending` on
  /// [AppConfig.apiBaseUrl] when deployed (verify on
  /// http://91.208.122.133:9091/swagger/index.html — see
  /// `docs/approvals_workflow_queue_9091.md`). Otherwise falls back to
  /// [fetchFinanceApprovals] with client-side paging.
  Future<PendingApprovalsResult> fetchPendingApprovalsPage({
    required String token,
    required int companyId,
    required int userId,
    int? branchId,
    String? searchTerm,
    List<String>? documentTypes,
    int skip = 0,
    int take = 25,
  }) async {
    final api = ApiClient(baseUrl: AppConfig.apiBaseUrl, token: token);
    final headers = _headers(branchId);
    try {
      final body = <String, dynamic>{
        'CompanyId': companyId,
        'UserId': userId,
        'Skip': skip,
        'Take': take,
      };
      if (branchId != null) {
        body['BranchId'] = branchId;
      }
      if (searchTerm != null && searchTerm.trim().isNotEmpty) {
        body['Search'] = searchTerm.trim();
      }
      if (documentTypes != null && documentTypes.isNotEmpty) {
        body['DocumentTypes'] = documentTypes;
      }
      final res = await api.post(
        '/api/WorkflowAllocation/pending',
        headers: headers,
        body: body,
      );
      if (res.statusCode >= 200 && res.statusCode < 300) {
        final page = parsePendingWorkflowQueuePage(jsonDecode(res.body));
        if (page != null) {
          final items = <FinanceApprovalItem>[];
          for (final r in page.items) {
            if (_pickStr(r, ['DocumentType', 'documentType']).trim().isEmpty) {
              continue;
            }
            items.add(financeApprovalItemFromPendingQueueRow(r));
          }
          return PendingApprovalsResult(
            items: items,
            totalCount: page.totalCount,
            fromServerQueue: true,
          );
        }
      }
    } catch (_) {
      // Queue endpoint not deployed or incompatible payload — use fallback.
    }

    final clientItems = await fetchFinanceApprovals(
      token: token,
      companyId: companyId,
      branchId: branchId,
      searchTerm: searchTerm,
    );
    var filtered = clientItems;
    if (documentTypes != null && documentTypes.isNotEmpty) {
      final set = documentTypes.map((e) => e.toLowerCase().trim()).toSet();
      filtered = clientItems
          .where(
            (e) => set.contains(e.documentType.toLowerCase().trim()),
          )
          .toList();
    }
    final safeSkip = skip.clamp(0, filtered.length);
    if (safeSkip >= filtered.length) {
      return PendingApprovalsResult(
        items: const [],
        totalCount: filtered.length,
        fromServerQueue: false,
      );
    }
    final end = (safeSkip + take) > filtered.length ? filtered.length : safeSkip + take;
    return PendingApprovalsResult(
      items: filtered.sublist(safeSkip, end),
      totalCount: filtered.length,
      fromServerQueue: false,
    );
  }

  Future<List<FinanceApprovalItem>> fetchFinanceApprovals({
    required String token,
    required int companyId,
    int? branchId,
    String? searchTerm,
  }) async {
    final api = ApiClient(baseUrl: AppConfig.apiBaseUrl, token: token);
    final headers = _headers(branchId);
    final body = <String, dynamic>{'skip': 0, 'take': 200};
    final globals = await _fetchGlobalStateNames(api, companyId, headers, body);
    final actions = await _fetchActions(api, companyId, headers, body);
    final workflows = await _fetchWorkflows(
      api,
      companyId,
      headers,
      body,
      globals,
    );
    final items = <FinanceApprovalItem>[];

    for (final workflow in workflows.where(
      (e) => e.isActive && e.documentType.isNotEmpty,
    )) {
      final transactions = await _fetchTransactions(
        api,
        workflow.documentType,
        companyId,
        headers,
        body,
      );
      for (final transaction in transactions) {
        final id = _intValue(transaction['Id'] ?? transaction['id']);
        if (id == null || id <= 0) continue;
        final state = workflow.detectState(transaction);
        if (state?.isEnd == true) continue;
        final availableActions = workflow.transitions
            .where((t) => state == null || t.fromStateId == state.id)
            .map((transition) {
              final action = actions[transition.actionId];
              if (action == null) return null;
              return WorkflowApprovalAction(
                transition: transition,
                action: action,
                toState: workflow.stateById(transition.toStateId),
              );
            })
            .whereType<WorkflowApprovalAction>()
            .toList();
        final attachmentCount = await _safeAttachmentCount(
          api,
          workflow.documentType,
          id,
          companyId,
          headers,
        );
        items.add(
          FinanceApprovalItem(
            workflow: workflow,
            transaction: transaction,
            currentState: state,
            actions: availableActions,
            attachmentCount: attachmentCount,
            fromServerQueue: false,
          ),
        );
      }
    }

    final q = (searchTerm ?? '').trim().toLowerCase();
    if (q.isEmpty) return items;
    return items.where((item) {
      return item.title.toLowerCase().contains(q) ||
          item.subtitle.toLowerCase().contains(q) ||
          item.transaction.values.any((v) => '$v'.toLowerCase().contains(q));
    }).toList();
  }

  Future<List<Map<String, dynamic>>> fetchWorkflowHistory({
    required String token,
    required String documentType,
    required int recordId,
  }) async {
    final api = ApiClient(baseUrl: AppConfig.apiBaseUrl, token: token);
    final res = await api.get(
      '/api/WorkflowAllocation/getbyid/$documentType/$recordId',
      headers: const <String, String>{'X-Tenant-Id': AppConfig.tenantId},
    );
    if (res.statusCode < 200 || res.statusCode >= 300) {
      return const <Map<String, dynamic>>[];
    }
    return ApiResponse.asMapList(jsonDecode(res.body));
  }

  Future<List<ApprovalAttachment>> fetchAttachments({
    required String token,
    required String sysModel,
    required int sysId,
    required int companyId,
  }) async {
    final api = ApiClient(baseUrl: AppConfig.apiBaseUrl, token: token);
    final res = await api.get(
      '/api/SysAttachment/getbysysmodelandsysid/$sysModel/$sysId/$companyId',
      headers: const <String, String>{'X-Tenant-Id': AppConfig.tenantId},
    );
    if (res.statusCode < 200 || res.statusCode >= 300) {
      return const <ApprovalAttachment>[];
    }
    return ApiResponse.asMapList(
      jsonDecode(res.body),
    ).map(ApprovalAttachment.fromJson).toList();
  }

  Future<void> submitWorkflowAction({
    required String token,
    required int companyId,
    required int? branchId,
    required int userId,
    required FinanceApprovalItem item,
    required WorkflowApprovalAction selectedAction,
    required String remarks,
    required List<PickedApprovalFile> files,
  }) async {
    final recordId = item.id;
    if (recordId == null) throw Exception('Transaction id not found.');
    final api = ApiClient(baseUrl: AppConfig.apiBaseUrl, token: token);
    final headers = _headers(branchId);
    for (final file in files) {
      await _uploadAttachment(
        api: api,
        headers: headers,
        companyId: companyId,
        branchId: branchId,
        userId: userId,
        sysModel: item.documentType,
        sysId: recordId,
        file: file,
      );
    }
    final res = await api.post(
      '/api/WorkflowAllocation/add',
      headers: headers,
      body: <String, dynamic>{
        'DocumentType': item.documentType,
        'DocumentId': recordId,
        'Action': selectedAction.action.name.isEmpty
            ? selectedAction.action.label
            : selectedAction.action.name,
        'FromState': item.currentState?.name,
        'ToState': selectedAction.toState?.name,
        'PerformedByUserId': userId,
        'PerformedOn': DateTime.now().toIso8601String(),
        'Remarks': remarks.trim().isEmpty ? null : remarks.trim(),
        'CompanyId': companyId,
        'Status': true,
        'CreatedByOrModifiedBy': userId,
      },
    );
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('Workflow action failed (HTTP ${res.statusCode}).');
    }
  }

  Future<TransactionDetail> fetchTransactionDetail({
    required String token,
    required String documentType,
    required int recordId,
  }) async {
    final api = ApiClient(baseUrl: AppConfig.apiBaseUrl, token: token);
    final headers = const <String, String>{'X-Tenant-Id': AppConfig.tenantId};
    Map<String, dynamic>? transaction;
    String? sourcePath;
    for (final path in [
      '/api/$documentType/detail/$recordId',
      '/api/$documentType/getbyid/$recordId',
    ]) {
      final res = await api.get(path, headers: headers);
      if (res.statusCode >= 200 && res.statusCode < 300) {
        transaction = ApiResponse.asMap(jsonDecode(res.body));
        sourcePath = path;
        if (transaction.isNotEmpty) break;
      }
    }
    if (transaction == null || sourcePath == null) {
      throw Exception('Transaction detail not found.');
    }

    Map<String, dynamic>? accounting;
    String? accountingPath;
    final extraPaths = <String>[
      if (documentType == 'AccAccountMove')
        '/api/AccAccountMove/getbyidalllines/$recordId',
      if (documentType == 'SaleInvoice' || documentType == 'LeaseInvoice')
        '/api/$documentType/accounting/$recordId',
    ];
    for (final path in extraPaths) {
      final res = await api.get(path, headers: headers);
      if (res.statusCode >= 200 && res.statusCode < 300) {
        accounting = ApiResponse.asMap(jsonDecode(res.body));
        accountingPath = path;
        break;
      }
    }
    return TransactionDetail(
      transaction: transaction,
      sourcePath: sourcePath,
      accounting: accounting,
      accountingPath: accountingPath,
    );
  }

  static bool actionRequiresRemarks(WorkflowAction action) =>
      action.requiresRemarks;

  static Map<String, dynamic> buildAttachmentDto({
    required PickedApprovalFile file,
    required String sysModel,
    required int sysId,
    required int companyId,
    required int? branchId,
    required int userId,
  }) {
    return <String, dynamic>{
      'Name': file.name,
      'Type': file.mimeType,
      'Datas': base64Encode(file.bytes),
      'DatasFname': file.name,
      'FileName': file.name,
      'MimeType': file.mimeType,
      'FileSize': file.size,
      'SysModel': sysModel,
      'SysId': sysId,
      'Public': false,
      'CompanyId': companyId,
      'BranchId': branchId,
      'Status': true,
      'CreatedByOrModifiedBy': userId,
      'IsExisting': false,
      'IsRemoved': false,
    };
  }

  Future<void> _uploadAttachment({
    required ApiClient api,
    required Map<String, String> headers,
    required int companyId,
    required int? branchId,
    required int userId,
    required String sysModel,
    required int sysId,
    required PickedApprovalFile file,
  }) async {
    final res = await api.post(
      '/api/SysAttachment/add',
      headers: headers,
      body: buildAttachmentDto(
        file: file,
        sysModel: sysModel,
        sysId: sysId,
        companyId: companyId,
        branchId: branchId,
        userId: userId,
      ),
    );
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('Attachment upload failed (HTTP ${res.statusCode}).');
    }
  }

  Future<Map<int, String>> _fetchGlobalStateNames(
    ApiClient api,
    int companyId,
    Map<String, String> headers,
    Map<String, dynamic> body,
  ) async {
    final res = await api.post(
      '/api/WorkflowGlobalState/getbycompanyid/$companyId',
      headers: headers,
      body: body,
    );
    if (res.statusCode < 200 || res.statusCode >= 300) {
      return const <int, String>{};
    }
    final map = <int, String>{};
    for (final item in ApiResponse.asMapList(jsonDecode(res.body))) {
      final id = _intValue(item['Id'] ?? item['id']);
      final name = _stringValue(item['StateName'] ?? item['stateName']);
      if (id != null && name != null) {
        map[id] = name;
      }
    }
    return map;
  }

  Future<Map<int, WorkflowAction>> _fetchActions(
    ApiClient api,
    int companyId,
    Map<String, String> headers,
    Map<String, dynamic> body,
  ) async {
    final res = await api.post(
      '/api/WorkflowAction/getbycompanyid/$companyId',
      headers: headers,
      body: body,
    );
    if (res.statusCode < 200 || res.statusCode >= 300) {
      return const <int, WorkflowAction>{};
    }
    final actions = <int, WorkflowAction>{};
    for (final item in ApiResponse.asMapList(jsonDecode(res.body))) {
      final action = WorkflowAction.fromJson(item);
      if (action.id > 0) {
        actions[action.id] = action;
      }
    }
    return actions;
  }

  Future<List<WorkflowDefinition>> _fetchWorkflows(
    ApiClient api,
    int companyId,
    Map<String, String> headers,
    Map<String, dynamic> body,
    Map<int, String> globalNames,
  ) async {
    final res = await api.post(
      '/api/Workflow/getbycompanyid/$companyId',
      headers: headers,
      body: body,
    );
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('Workflow API failed (HTTP ${res.statusCode}).');
    }
    return ApiResponse.asMapList(jsonDecode(res.body))
        .map((e) => WorkflowDefinition.fromJson(e, globalNames))
        .where((e) => e.documentType.isNotEmpty)
        .toList();
  }

  Future<List<Map<String, dynamic>>> _fetchTransactions(
    ApiClient api,
    String documentType,
    int companyId,
    Map<String, String> headers,
    Map<String, dynamic> body,
  ) async {
    final res = await api.post(
      '/api/$documentType/getbycompanyid/$companyId',
      headers: headers,
      body: body,
    );
    if (res.statusCode < 200 || res.statusCode >= 300) {
      return const <Map<String, dynamic>>[];
    }
    return ApiResponse.asMapList(jsonDecode(res.body));
  }

  Future<int> _safeAttachmentCount(
    ApiClient api,
    String sysModel,
    int sysId,
    int companyId,
    Map<String, String> headers,
  ) async {
    try {
      final res = await api.get(
        '/api/SysAttachment/getbysysmodelandsysid/$sysModel/$sysId/$companyId',
        headers: headers,
      );
      if (res.statusCode < 200 || res.statusCode >= 300) {
        return 0;
      }
      return ApiResponse.asMapList(jsonDecode(res.body)).length;
    } catch (_) {
      return 0;
    }
  }

  Map<String, String> _headers(int? branchId) {
    return <String, String>{
      'X-Tenant-Id': AppConfig.tenantId,
      if (branchId != null) 'X-Branch-Id': branchId.toString(),
    };
  }

  static Future<({String token, int companyId, int? branchId, int userId})>
  readSession() async {
    final token = await AppStorage.getToken();
    final companyId = await AppStorage.getCompanyId();
    final branchId = await AppStorage.getBranchId();
    final userId = await AppStorage.getUserId();
    if (token == null || token.trim().isEmpty) {
      throw Exception('Session expired. Please login again.');
    }
    if (companyId == null || companyId <= 0) {
      throw Exception('Company not selected. Please re-login.');
    }
    if (userId == null || userId <= 0) {
      throw Exception('User not found. Please re-login.');
    }
    return (
      token: token.trim(),
      companyId: companyId,
      branchId: branchId,
      userId: userId,
    );
  }
}

dynamic _readCaseInsensitive(Map<String, dynamic> map, String key) {
  if (map.containsKey(key)) {
    return map[key];
  }
  final lower = key.toLowerCase();
  for (final entry in map.entries) {
    if (entry.key.toLowerCase() == lower) {
      return entry.value;
    }
  }
  return null;
}

List<Map<String, dynamic>> _decodeArray(dynamic value) {
  if (value is List) {
    return value
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }
  if (value is String && value.trim().isNotEmpty) {
    try {
      final decoded = jsonDecode(value);
      if (decoded is List) {
        return decoded
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
      }
    } catch (_) {
      return const <Map<String, dynamic>>[];
    }
  }
  return const <Map<String, dynamic>>[];
}

int? _intValue(dynamic value) {
  if (value is int) {
    return value;
  }
  if (value is num) {
    return value.toInt();
  }
  return int.tryParse('$value');
}

bool _boolValue(dynamic value) {
  if (value is bool) {
    return value;
  }
  if (value is num) {
    return value != 0;
  }
  final raw = '$value'.trim().toLowerCase();
  return raw == 'true' || raw == '1' || raw == 'yes';
}

String? _stringValue(dynamic value) {
  final raw = value?.toString().trim();
  return raw == null || raw.isEmpty || raw == 'null' ? null : raw;
}
