// Stakeholder Registration form screen.
//
// UI-only: this is a local form layout (no API calls yet).
// Responsive: single column on phones, two columns on wider layouts.
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../ui/widgets/app_card.dart';

class StakeholderRegistrationPage extends StatefulWidget {
  const StakeholderRegistrationPage({super.key});

  @override
  State<StakeholderRegistrationPage> createState() => _StakeholderRegistrationPageState();
}

class _StakeholderRegistrationPageState extends State<StakeholderRegistrationPage> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _companyName = TextEditingController();
  final _tradeLicenseNo = TextEditingController();
  final _taxNumber = TextEditingController();
  final _address = TextEditingController();

  // Documents tab (UI-only)
  final _docFileName = TextEditingController();
  final _docFilePath = TextEditingController();
  String? _docType;
  final List<_LocalDocument> _docs = <_LocalDocument>[];

  String? _registrationType;
  String? _country;
  String? _state;
  String? _city;
  int _tabIndex = 0; // 0 = Registration, 1 = Documents (UI only)

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _companyName.dispose();
    _tradeLicenseNo.dispose();
    _taxNumber.dispose();
    _address.dispose();
    _docFileName.dispose();
    _docFilePath.dispose();
    super.dispose();
  }

  void _reset() {
    _name.clear();
    _email.clear();
    _phone.clear();
    _companyName.clear();
    _tradeLicenseNo.clear();
    _taxNumber.clear();
    _address.clear();
    setState(() {
      _registrationType = null;
      _country = null;
      _state = null;
      _city = null;
    });
  }

  void _resetDocInputs() {
    _docFileName.clear();
    _docFilePath.clear();
    setState(() => _docType = null);
  }

  void _chooseFile() {
    // UI-only placeholder. Replace with file_picker/image_picker when backend is ready.
    setState(() {
      _docFileName.text = _docFileName.text.isEmpty ? 'document.pdf' : _docFileName.text;
      _docFilePath.text = _docFilePath.text.isEmpty ? '/storage/emulated/0/Download/document.pdf' : _docFilePath.text;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('File chooser (UI only).')),
    );
  }

  void _addDocument() {
    final type = _docType;
    if (type == null || type.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select Document Type.')),
      );
      return;
    }
    if (_docFileName.text.trim().isEmpty || _docFilePath.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please choose a document file.')),
      );
      return;
    }
    setState(() {
      _docs.add(
        _LocalDocument(
          type: type.trim(),
          fileName: _docFileName.text.trim(),
          filePath: _docFilePath.text.trim(),
        ),
      );
    });
    _resetDocInputs();
  }

  void _submit() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Saved (UI only).')),
    );
  }

  InputDecoration _decoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: AppColors.mutedText),
      floatingLabelStyle: const TextStyle(color: AppColors.primaryDark, fontWeight: FontWeight.w600),
      filled: true,
      fillColor: AppColors.cardBackground,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.borderSubtle, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.primaryBlue, width: 1.2),
      ),
    );
  }

  Widget _field({
    required String label,
    required TextEditingController controller,
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      decoration: _decoration(label),
    );
  }

  Widget _dropdown({
    required String label,
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
    String? hint,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
      onChanged: onChanged,
      decoration: _decoration(label),
      hint: hint == null ? null : Text(hint),
    );
  }

  Widget _tabs() {
    final textStyle = Theme.of(context).textTheme.bodySmall?.copyWith(
          color: AppColors.mutedText,
          fontWeight: FontWeight.w600,
        );
    Widget pill({required String label, required int index}) {
      final selected = _tabIndex == index;
      return InkWell(
        onTap: () => setState(() => _tabIndex = index),
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? AppColors.primaryBlue.withValues(alpha: 0.10) : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: selected ? AppColors.primaryBlue.withValues(alpha: 0.35) : AppColors.borderSubtle),
          ),
          child: Text(
            label,
            style: textStyle?.copyWith(color: selected ? AppColors.primaryBlue : AppColors.mutedText),
          ),
        ),
      );
    }

    return Row(
      children: [
        pill(label: 'Registration', index: 0),
        const SizedBox(width: kSpaceSM),
        pill(label: 'Documents', index: 1),
      ],
    );
  }

  Widget _documentsPlaceholder() {
    final maxWidth = MediaQuery.sizeOf(context).width;
    final bool wide = maxWidth >= 720;

    Widget row3(Widget a, Widget b, Widget c) {
      if (!wide) {
        return Column(
          children: [
            a,
            const SizedBox(height: kSpaceMD),
            b,
            const SizedBox(height: kSpaceMD),
            c,
          ],
        );
      }
      return Row(
        children: [
          Expanded(child: a),
          const SizedBox(width: kSpaceMD),
          Expanded(child: b),
          const SizedBox(width: kSpaceMD),
          Expanded(child: c),
        ],
      );
    }

    Widget headerRow() {
      Text cell(String t) => Text(
            t,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.mutedText,
                  fontWeight: FontWeight.w700,
                ),
          );
      if (!wide) return const SizedBox.shrink();
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Expanded(flex: 2, child: cell('Type')),
            Expanded(flex: 2, child: cell('File Name')),
            Expanded(flex: 3, child: cell('File Path')),
            Expanded(flex: 1, child: cell('Preview')),
            Expanded(flex: 1, child: cell('Action')),
          ],
        ),
      );
    }

    Widget docRow(_LocalDocument d, int index) {
      if (!wide) {
        return AppCard(
          margin: const EdgeInsets.only(bottom: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(d.type, style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
              const SizedBox(height: 6),
              Text(d.fileName, style: const TextStyle(color: AppColors.primaryDark)),
              const SizedBox(height: 4),
              Text(d.filePath, style: const TextStyle(color: AppColors.mutedText, fontSize: 12)),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _showDocPreview(d),
                      icon: const Icon(Icons.visibility_outlined, size: 18),
                      label: const Text('Preview'),
                    ),
                  ),
                  const SizedBox(width: kSpaceSM),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => setState(() => _docs.removeAt(index)),
                      icon: const Icon(Icons.delete_outline, size: 18),
                      label: const Text('Delete'),
                      style: OutlinedButton.styleFrom(foregroundColor: Colors.red.shade700),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      }

      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Expanded(flex: 2, child: Text(d.type, overflow: TextOverflow.ellipsis)),
            Expanded(flex: 2, child: Text(d.fileName, overflow: TextOverflow.ellipsis)),
            Expanded(flex: 3, child: Text(d.filePath, overflow: TextOverflow.ellipsis)),
            Expanded(
              flex: 1,
              child: Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  tooltip: 'Preview',
                  onPressed: () => _showDocPreview(d),
                  icon: const Icon(Icons.visibility_outlined, color: AppColors.primaryBlue),
                ),
              ),
            ),
            Expanded(
              flex: 1,
              child: Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  tooltip: 'Delete',
                  onPressed: () => setState(() => _docs.removeAt(index)),
                  icon: Icon(Icons.delete_outline, color: Colors.red.shade700),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Documents',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
              ),
              const SizedBox(height: kSpaceLG),
              row3(
                _dropdown(
                  label: 'Document Type',
                  value: _docType,
                  hint: 'Select Document Type',
                  items: const ['Passport', 'Emirates ID', 'Trade License', 'Other'],
                  onChanged: (v) => setState(() => _docType = v),
                ),
                _field(label: 'File Name', controller: _docFileName),
                _field(label: 'File Path', controller: _docFilePath),
              ),
              const SizedBox(height: kSpaceMD),
              if (!wide)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Upload Document',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.mutedText,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 44,
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _chooseFile,
                        icon: const Icon(Icons.attach_file_rounded, size: 18),
                        label: const Text('Choose file'),
                      ),
                    ),
                    const SizedBox(height: kSpaceSM),
                    SizedBox(
                      height: 44,
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _addDocument,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryBlue,
                          foregroundColor: AppColors.cardBackground,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          elevation: 0,
                        ),
                        child: const Text('Add Document'),
                      ),
                    ),
                  ],
                )
              else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Upload Document',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: AppColors.mutedText,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                          const SizedBox(height: 8),
                          SizedBox(
                            height: 44,
                            child: OutlinedButton.icon(
                              onPressed: _chooseFile,
                              icon: const Icon(Icons.attach_file_rounded, size: 18),
                              label: const Text('Choose file'),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: kSpaceMD),
                    SizedBox(
                      height: 44,
                      child: ElevatedButton(
                        onPressed: _addDocument,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryBlue,
                          foregroundColor: AppColors.cardBackground,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          elevation: 0,
                        ),
                        child: const Text('Add Document'),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
        const SizedBox(height: kSpaceLG),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              headerRow(),
              if (_docs.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    'No documents added yet.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.mutedText),
                  ),
                )
              else
                ..._docs.asMap().entries.map((e) => docRow(e.value, e.key)),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _showDocPreview(_LocalDocument d) async {
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Preview'),
        content: Text('${d.fileName}\n\n${d.filePath}'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Close')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final maxWidth = MediaQuery.sizeOf(context).width;
    final bool twoCol = maxWidth >= 720;

    Widget row2(Widget a, Widget b) {
      if (!twoCol) {
        return Column(
          children: [
            a,
            const SizedBox(height: kSpaceMD),
            b,
          ],
        );
      }
      return Row(
        children: [
          Expanded(child: a),
          const SizedBox(width: kSpaceMD),
          Expanded(child: b),
        ],
      );
    }

    return Scaffold(
      backgroundColor: AppColors.surfaceWhite,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.primaryDark,
        title: const Text('Stakeholder Registration'),
      ),
      body: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Background image.
            // NOTE: don't silently hide failures; show a tiny hint in debug builds.
            IgnorePointer(
              child: Opacity(
                // The previous (0.22) + bright overlay could make the image look invisible.
                opacity: 0.62,
                child: Image.asset(
                  'assets/images/registration_bg.jpg.jpg',
                  fit: BoxFit.cover,
                  alignment: Alignment.topCenter,
                  filterQuality: FilterQuality.medium,
                  errorBuilder: (_, error, __) {
                    assert(() {
                      // ignore: avoid_print
                      print('StakeholderRegistrationPage background failed: $error');
                      return true;
                    }());
                    return const Align(
                      alignment: Alignment.topCenter,
                      child: Padding(
                        padding: EdgeInsets.only(top: 8),
                        child: Text(
                          'Background image not found: assets/images/registration_bg.jpg',
                          style: TextStyle(fontSize: 11, color: AppColors.mutedText),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            // Subtle overlay for readability.
            const IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0x00FFFFFF), // fully transparent (no white overlay)
                      Color(0x00F7FAFF), // fully transparent (no tint overlay)
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ),
            ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              children: [
                _tabs(),
                const SizedBox(height: kSpaceMD),
                if (_tabIndex == 1) ...[
                  _documentsPlaceholder(),
                ] else ...[
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Registration Details',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                        ),
                        const SizedBox(height: kSpaceLG),
                        row2(
                          _dropdown(
                            label: 'Registration Type',
                            value: _registrationType,
                            hint: 'Select',
                            items: const ['Individual', 'Company'],
                            onChanged: (v) => setState(() => _registrationType = v),
                          ),
                          _field(label: 'Name', controller: _name),
                        ),
                        const SizedBox(height: kSpaceMD),
                        row2(
                          _field(label: 'Email', controller: _email, keyboardType: TextInputType.emailAddress),
                          _field(label: 'Phone', controller: _phone, keyboardType: TextInputType.phone),
                        ),
                        const SizedBox(height: kSpaceMD),
                        row2(
                          _field(label: 'Company Name', controller: _companyName),
                          _field(label: 'Trade License No', controller: _tradeLicenseNo),
                        ),
                        const SizedBox(height: kSpaceMD),
                        row2(
                          _field(label: 'Tax Number', controller: _taxNumber),
                          _dropdown(
                            label: 'Country',
                            value: _country,
                            hint: 'Nothing selected',
                            items: const ['United Arab Emirates', 'Pakistan', 'Saudi Arabia'],
                            onChanged: (v) => setState(() => _country = v),
                          ),
                        ),
                        const SizedBox(height: kSpaceMD),
                        row2(
                          _dropdown(
                            label: 'State',
                            value: _state,
                            hint: 'Select a state',
                            items: const ['Dubai', 'Abu Dhabi', 'Sharjah'],
                            onChanged: (v) => setState(() => _state = v),
                          ),
                          _dropdown(
                            label: 'City',
                            value: _city,
                            hint: 'Select a city',
                            items: const ['Dubai', 'Abu Dhabi', 'Sharjah'],
                            onChanged: (v) => setState(() => _city = v),
                          ),
                        ),
                        const SizedBox(height: kSpaceMD),
                        _field(label: 'Address', controller: _address, maxLines: 3),
                        const SizedBox(height: kSpaceLG),
                        Row(
                          children: [
                            Expanded(
                              child: SizedBox(
                                height: 44,
                                child: ElevatedButton(
                                  onPressed: _submit,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primaryBlue,
                                    foregroundColor: AppColors.cardBackground,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                    elevation: 0,
                                    minimumSize: const Size(0, 44),
                                  ),
                                  child: const Text('Submit'),
                                ),
                              ),
                            ),
                            const SizedBox(width: kSpaceSM),
                            Expanded(
                              child: SizedBox(
                                height: 44,
                                child: OutlinedButton(
                                  onPressed: _reset,
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppColors.primaryDark,
                                    side: const BorderSide(color: AppColors.borderSubtle),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                    minimumSize: const Size(0, 44),
                                  ),
                                  child: const Text('Reset'),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: kSpaceXL),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LocalDocument {
  final String type;
  final String fileName;
  final String filePath;

  const _LocalDocument({
    required this.type,
    required this.fileName,
    required this.filePath,
  });
}

