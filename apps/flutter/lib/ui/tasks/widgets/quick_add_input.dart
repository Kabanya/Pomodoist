import 'package:pomodoist/ui/tasks/widgets/task_menu_items.dart';
import 'package:pomodoist/ui/core/themes/app_theme.dart';
import 'package:pomodoist/ui/tasks/widgets/project_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pomodoist/ui/core/localization/app_l10n.dart';
import 'package:pomodoist/ui/core/widgets/shortcut_hints.dart';
import 'package:pomodoist/ui/tasks/view_models/quick_add_text_controller.dart';
import 'package:pomodoist/ui/tasks/view_models/quick_add_view_model.dart';
import 'package:pomodoist/ui/tasks/widgets/label_icon.dart';

class QuickAddInput extends ConsumerStatefulWidget {
  const QuickAddInput({
    required this.controller,
    required this.decoration,
    this.textFieldKey,
    this.focusNode,
    this.style,
    this.maxLines = 1,
    this.autofocus = false,
    this.enabled = true,
    this.textInputAction = TextInputAction.done,
    this.onSubmitted,
    this.onChanged,
    super.key,
  });

  final QuickAddTextController controller;
  final InputDecoration decoration;
  final Key? textFieldKey;
  final FocusNode? focusNode;
  final TextStyle? style;
  final int? maxLines;
  final bool autofocus;
  final bool enabled;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onChanged;

  @override
  ConsumerState<QuickAddInput> createState() => _QuickAddInputState();
}

class _QuickAddInputState extends ConsumerState<QuickAddInput> {
  late FocusNode _focusNode;
  late bool _ownsFocusNode;
  TextEditingValue? _lastValueWithSuggestions;
  TextEditingValue? _valueBeforeSelection;
  String? _hiddenForText;

  @override
  void initState() {
    super.initState();
    _focusNode = widget.focusNode ?? FocusNode();
    _ownsFocusNode = widget.focusNode == null;
    widget.controller.addListener(_handleTextChanged);
  }

  @override
  void didUpdateWidget(covariant QuickAddInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_handleTextChanged);
      widget.controller.addListener(_handleTextChanged);
      _lastValueWithSuggestions = null;
      _hiddenForText = null;
    }
    if (oldWidget.focusNode != widget.focusNode) {
      if (_ownsFocusNode) {
        _focusNode.dispose();
      }
      _focusNode = widget.focusNode ?? FocusNode();
      _ownsFocusNode = widget.focusNode == null;
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_handleTextChanged);
    if (_ownsFocusNode) {
      _focusNode.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final inputState = ref.watch(quickAddInputViewModelProvider);
    final viewModel = ref.read(quickAddInputViewModelProvider.notifier);
    final decoration = widget.decoration.copyWith(hintText: inputState.hint);
    return RawAutocomplete<QuickAddSuggestion>(
      textEditingController: widget.controller,
      focusNode: _focusNode,
      displayStringForOption: (option) => option.name,
      optionsBuilder: (value) {
        if (_hiddenForText == value.text) {
          _lastValueWithSuggestions = null;
          return const <QuickAddSuggestion>[];
        }
        final suggestions = viewModel.suggestions(value).toList();
        _lastValueWithSuggestions = suggestions.isEmpty ? null : value;
        return suggestions;
      },
      onSelected: _insertSuggestion,
      fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
        final showHints =
            _hiddenForText != controller.text &&
            viewModel.suggestions(controller.value).isNotEmpty;
        return ShortcutHintsScope(
          enabled: widget.enabled && showHints,
          identity: showHints,
          hints: [
            ShortcutHint(
              context.l10n.shortcutHintsAcceptSuggestion,
              'Enter / Tab',
            ),
            ShortcutHint(context.l10n.commonClose, 'Esc'),
          ],
          child: Focus(
            onKeyEvent: (node, event) {
              if (event is! KeyDownEvent) {
                return KeyEventResult.ignored;
              }
              final key = event.logicalKey;
              if (key != LogicalKeyboardKey.escape &&
                  key != LogicalKeyboardKey.enter &&
                  key != LogicalKeyboardKey.numpadEnter &&
                  key != LogicalKeyboardKey.tab) {
                return KeyEventResult.ignored;
              }
              if (_hiddenForText == controller.text ||
                  viewModel.suggestions(controller.value).isEmpty) {
                return KeyEventResult.ignored;
              }
              if (key == LogicalKeyboardKey.escape) {
                setState(() => _hiddenForText = controller.text);
                return KeyEventResult.handled;
              }
              _valueBeforeSelection = controller.value;
              onFieldSubmitted();
              // Moving the caret can match a token without opening the
              // autocomplete overlay. Only consume a real selection.
              if (_valueBeforeSelection != null) {
                _valueBeforeSelection = null;
                return KeyEventResult.ignored;
              }
              return KeyEventResult.handled;
            },
            child: TextField(
              key: widget.textFieldKey,
              controller: controller,
              focusNode: focusNode,
              autofocus: widget.autofocus,
              selectAllOnFocus: false,
              enabled: widget.enabled,
              minLines: 1,
              maxLines: widget.maxLines,
              style: widget.style,
              textInputAction: widget.textInputAction,
              decoration: decoration,
              onSubmitted: widget.onSubmitted,
              onChanged: widget.onChanged,
            ),
          ),
        );
      },
      optionsViewBuilder: (context, onSelected, options) {
        if (_hiddenForText == widget.controller.text) {
          return const SizedBox.shrink();
        }
        final items = options.toList();
        final colors = context.appColors;
        return Align(
          alignment: AlignmentDirectional.topStart,
          child: Container(
            margin: const EdgeInsets.only(top: 4),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: colors.border),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: .08),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxHeight: 280,
                minWidth: 220,
                maxWidth: 360,
              ),
              child: ListView.builder(
                padding: const EdgeInsets.all(4),
                shrinkWrap: true,
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final option = items[index];
                  final label = option.marker == '@'
                      ? inputState.labels
                            .where((item) => item.name == option.name)
                            .firstOrNull
                      : null;
                  final highlighted =
                      AutocompleteHighlightedOption.of(context) == index;
                  final project = option.marker == '@'
                      ? null
                      : inputState.projects
                            .where((item) => item.name == option.name)
                            .firstOrNull;
                  return TaskMenuRow(
                    key: ValueKey(
                      'quick-add-suggestion-${option.marker}${option.name}',
                    ),
                    canRequestFocus: false,
                    highlighted: highlighted,
                    leading: Semantics(
                      label: option.marker,
                      child: label != null
                          ? LabelIconView(label: label, size: 18)
                          : project != null
                          ? ProjectChoiceIcon(project: project, size: 18)
                          : Text(option.marker),
                    ),
                    title: option.name,
                    onPressed: () {
                      _valueBeforeSelection = widget.controller.value;
                      onSelected(option);
                    },
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }

  void _handleTextChanged() {
    final value = widget.controller.value;
    final previous = _lastValueWithSuggestions;
    // RawAutocomplete retains its old options on selection-only edits.
    // Don't apply a project or label suggestion at a different caret.
    if (previous != null &&
        previous.text == value.text &&
        previous.selection != value.selection) {
      setState(() => _hiddenForText = value.text);
    } else if (_hiddenForText != null && _hiddenForText != value.text) {
      setState(() => _hiddenForText = null);
    }
  }

  void _insertSuggestion(QuickAddSuggestion suggestion) {
    final value =
        _valueBeforeSelection ??
        _lastValueWithSuggestions ??
        widget.controller.value;
    _valueBeforeSelection = null;
    final token = ActiveQuickAddToken.from(value);
    if (token == null) {
      return;
    }
    final replacement =
        '${suggestion.marker}${quickAddTokenValue(suggestion.name)} ';
    final text = value.text.replaceRange(token.start, token.end, replacement);
    final offset = token.start + replacement.length;
    widget.controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: offset),
    );
    _lastValueWithSuggestions = null;
    _hiddenForText = text;
    widget.onChanged?.call(text);
  }
}
