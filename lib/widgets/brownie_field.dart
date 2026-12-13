import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme.dart';

/// Text field with a cocoa glass look and a soft caramel glow on focus.
class BrownieField extends StatefulWidget {
  const BrownieField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.obscure = false,
    this.onToggleObscure,
    this.prefix,
    this.keyboardType,
    this.textInputAction = TextInputAction.next,
    this.inputFormatters,
    this.validator,
    this.autofillHints,
    this.onSubmitted,
    this.focusNode,
    this.enabled = true,
  });

  final TextEditingController controller;
  final String label;
  final String? hint;
  final bool obscure;
  final VoidCallback? onToggleObscure;
  final Widget? prefix;
  final TextInputType? keyboardType;
  final TextInputAction textInputAction;
  final List<TextInputFormatter>? inputFormatters;
  final String? Function(String?)? validator;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onSubmitted;
  final FocusNode? focusNode;
  final bool enabled;

  @override
  State<BrownieField> createState() => _BrownieFieldState();
}

class _BrownieFieldState extends State<BrownieField> {
  late final bool _ownsNode = widget.focusNode == null;
  late final FocusNode _node = widget.focusNode ?? FocusNode();
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _node.addListener(_onFocus);
  }

  void _onFocus() {
    if (_focused != _node.hasFocus) {
      setState(() => _focused = _node.hasFocus);
    }
  }

  @override
  void dispose() {
    _node.removeListener(_onFocus);
    if (_ownsNode) _node.dispose();
    super.dispose();
  }

  OutlineInputBorder _border(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: <BoxShadow>[
          if (_focused)
            BoxShadow(
              color: Palette.caramel.withOpacity(0.22),
              blurRadius: 26,
              spreadRadius: -4,
              offset: const Offset(0, 8),
            ),
        ],
      ),
      child: TextFormField(
        controller: widget.controller,
        focusNode: _node,
        enabled: widget.enabled,
        obscureText: widget.obscure,
        keyboardType: widget.keyboardType,
        textInputAction: widget.textInputAction,
        inputFormatters: widget.inputFormatters,
        validator: widget.validator,
        autofillHints: widget.autofillHints,
        onFieldSubmitted: widget.onSubmitted,
        cursorColor: Palette.gold,
        cursorRadius: const Radius.circular(2),
        style: bodyStyle(
          size: 15,
          color: Palette.cream,
          weight: FontWeight.w500,
        ),
        decoration: InputDecoration(
          labelText: widget.label,
          hintText: widget.hint,
          prefixIcon: widget.prefix,
          prefixIconConstraints: const BoxConstraints(
            minWidth: 0,
            minHeight: 0,
          ),
          suffixIcon: widget.onToggleObscure == null
              ? null
              : IconButton(
                  onPressed: widget.onToggleObscure,
                  icon: Icon(
                    widget.obscure
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    size: 19,
                    color: Palette.muted,
                  ),
                  splashRadius: 20,
                ),
          filled: true,
          fillColor: const Color(0xFF1E120B),
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 19,
          ),
          labelStyle: bodyStyle(
            size: 13,
            color: Palette.muted,
            letterSpacing: 0.3,
          ),
          floatingLabelStyle: bodyStyle(
            size: 11.5,
            color: Palette.gold,
            weight: FontWeight.w600,
            letterSpacing: 0.6,
          ),
          hintStyle: bodyStyle(
            size: 14,
            color: Palette.muted.withOpacity(0.45),
          ),
          errorStyle: bodyStyle(size: 11.5, color: Palette.danger, height: 1.4),
          enabledBorder: _border(Colors.white.withOpacity(0.07)),
          focusedBorder: _border(Palette.caramel.withOpacity(0.85), width: 1.4),
          errorBorder: _border(Palette.danger.withOpacity(0.5)),
          focusedErrorBorder:
              _border(Palette.danger.withOpacity(0.85), width: 1.4),
          disabledBorder: _border(Colors.white.withOpacity(0.04)),
        ),
      ),
    );
  }
}
