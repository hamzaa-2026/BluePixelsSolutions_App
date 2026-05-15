import 'package:flutter/material.dart';

import 'sysmenu_async_page.dart';
import 'sysmenu_grid_page.dart';

class SysMenuServerPage extends StatefulWidget {
  final String token;
  final int companyId;
  final int? branchId;

  const SysMenuServerPage({
    super.key,
    required this.token,
    required this.companyId,
    this.branchId,
  });

  @override
  State<SysMenuServerPage> createState() => _SysMenuServerPageState();
}

class _SysMenuServerPageState extends State<SysMenuServerPage> {
  bool _fallbackToAsync = false;

  @override
  Widget build(BuildContext context) {
    // Prefer server-side paging/sorting/filtering.
    // If backend still returns 500, user can switch to async list (works today).
    if (_fallbackToAsync) {
      return SysMenuAsyncPage(token: widget.token, companyId: widget.companyId);
    }

    return Column(
      children: [
        Expanded(
          child: SysMenuGridPage(
            token: widget.token,
            companyId: widget.companyId,
            branchId: widget.branchId,
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
            child: Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () => setState(() => _fallbackToAsync = true),
                icon: const Icon(Icons.list_alt_rounded),
                label: const Text('Fallback: list'),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

