import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../tokens.dart';

/// One-time code input drawn as separate boxes.
///
/// A single invisible TextField sits on top of the boxes, so the keyboard,
/// paste and SMS autofill all behave like a normal field. Label above, error
/// below, as the design language asks.
class WmCodeInput extends StatefulWidget {
  const WmCodeInput({
    super.key,
    this.controller,
    this.length = 6,
    this.label = '6-digit code',
    this.errorText,
    this.enabled = true,
    this.autofocus = false,
    this.onChanged,
    this.onCompleted,
  });

  final TextEditingController? controller;
  final int length;
  final String label;
  final String? errorText;
  final bool enabled;
  final bool autofocus;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onCompleted;

  @override
  State<WmCodeInput> createState() => _WmCodeInputState();
}

class _WmCodeInputState extends State<WmCodeInput> {
  TextEditingController? _own;
  final _focus = FocusNode();

  TextEditingController get _controller => widget.controller ?? (_own ??= TextEditingController());

  @override
  void initState() {
    super.initState();
    _controller.addListener(_redraw);
    _focus.addListener(_redraw);
  }

  @override
  void didUpdateWidget(covariant WmCodeInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      (oldWidget.controller ?? _own)?.removeListener(_redraw);
      _controller.addListener(_redraw);
    }
  }

  void _redraw() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _controller.removeListener(_redraw);
    _own?.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = WmColors.of(context);
    final text = _controller.text;
    final hasError = widget.errorText != null;
    final focused = _focus.hasFocus;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.label, style: WmText.caption.copyWith(color: c.textSecondary)),
        const SizedBox(height: WmSpace.sm),
        Stack(
          children: [
            ExcludeSemantics(
              child: Row(
                children: [
                  for (var i = 0; i < widget.length; i++)
                    Expanded(
                      child: AnimatedContainer(
                        duration: WmMotion.of(context),
                        curve: WmMotion.curve,
                        constraints: const BoxConstraints(minHeight: WmSize.button),
                        margin: EdgeInsets.only(right: i == widget.length - 1 ? 0 : WmSpace.sm),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: widget.enabled ? c.surface : c.surfaceMuted,
                          borderRadius: BorderRadius.circular(WmRadius.input),
                          border: Border.all(
                            color: hasError ? c.error : (focused && i == text.length ? c.primary : c.border),
                            width: (focused && i == text.length) || hasError ? 2 : 1,
                          ),
                        ),
                        child: Text(
                          i < text.length ? text[i] : '',
                          style: WmText.heading.copyWith(
                            color: c.textPrimary,
                            fontWeight: FontWeight.w600,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Positioned.fill(
              child: Opacity(
                opacity: 0,
                alwaysIncludeSemantics: true,
                child: TextField(
                  controller: _controller,
                  focusNode: _focus,
                  enabled: widget.enabled,
                  autofocus: widget.autofocus,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.oneTimeCode],
                  maxLength: widget.length,
                  showCursor: false,
                  enableInteractiveSelection: false,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(
                    counterText: '',
                    border: InputBorder.none,
                    labelText: widget.label,
                    errorText: widget.errorText,
                  ),
                  onChanged: (value) {
                    widget.onChanged?.call(value);
                    if (value.length == widget.length) {
                      widget.onCompleted?.call(value);
                    }
                  },
                ),
              ),
            ),
          ],
        ),
        AnimatedSize(
          duration: WmMotion.of(context),
          curve: WmMotion.curve,
          alignment: Alignment.topLeft,
          child:
              hasError
                  ? Padding(
                    padding: const EdgeInsets.only(top: WmSpace.sm),
                    child: ExcludeSemantics(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.error_outline, size: 18, color: c.error),
                          const SizedBox(width: WmSpace.xs),
                          Expanded(child: Text(widget.errorText!, style: WmText.caption.copyWith(color: c.error))),
                        ],
                      ),
                    ),
                  )
                  : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}
