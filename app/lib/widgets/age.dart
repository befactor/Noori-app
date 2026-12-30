import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app.dart';
import '../core/theme.dart';
import '../screens/own.dart' show fieldLook;
import 'fit.dart';
import 'kid.dart';

/// An age that was typed, 2 to 18, also with Arabic digits from the keyboard.
int? readAge(String x) {
  final a = int.tryParse(x.trim().replaceAllMapped(RegExp('[٠-٩]'), (m) => '${m[0]!.codeUnitAt(0) - 0x0660}'));
  return a == null || a < 2 || a > 18 ? null : a;
}

/// The child's age: 3 to 10 to touch, and "other", which opens a field beside the title. [onReady] is told false
/// while the field holds no good age.
class AgePick extends StatefulWidget {
  const AgePick({super.key, this.title, this.onReady});
  final String? title;
  final ValueChanged<bool>? onReady;
  @override
  State<AgePick> createState() => _AgePickState();
}

class _AgePickState extends State<AgePick> {
  late final int _was = App.read(context).store.age;
  late bool _other = _was < 3 || _was > 10;
  late final _text = TextEditingController(text: _other ? App.read(context).store.num(_was) : '');
  final _focus = FocusNode();

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _pick(int a) {
    FocusManager.instance.primaryFocus?.unfocus();
    App.read(context).store.setChild(age: a);
    setState(() => _other = false);
    widget.onReady?.call(true);
  }

  void _custom() {
    setState(() {
      _other = true;
      _text.clear();
    });
    widget.onReady?.call(false);
    WidgetsBinding.instance.addPostFrameCallback((_) => _focus.requestFocus());
  }

  void _typed(String v) {
    final a = readAge(v);
    if (a != null) App.read(context).store.setChild(age: a);
    setState(() {});
    widget.onReady?.call(a != null);
  }

  @override
  Widget build(BuildContext context) {
    final app = App.of(context), t = app.t, s = app.store, short = isShort(context), h = short ? 42.0 : 56.0;
    Widget chip(String text, bool on, VoidCallback f, {int flex = 1}) => Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(4, 6, 4, 0),
        child: Press(
          label: text,
          onTap: f,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            height: h,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(
              color: on ? app.world.acc : Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: on ? app.world.acc : app.world.line, width: 2),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(text, style: disp(short ? 21 : 25, h: 1.2)),
            ),
          ),
        ),
      ),
    );
    final v = _text.text.trim(), bad = _other && v.isNotEmpty && v != '1' && v != '١' && readAge(v) == null;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: short ? 42 : 52,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(widget.title ?? t('العمر', 'Age'), style: (widget.title == null ? white : disp)(short ? 20 : 24, h: 1.2)),
                ),
              ),
              if (_other) ...[
                const SizedBox(width: 10),
                SizedBox(
                  width: 84,
                  child: Semantics(
                    label: t('اكتب العمر', 'Type the age'),
                    child: TextField(
                      key: const ValueKey('age'),
                      controller: _text,
                      focusNode: _focus,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.allow(RegExp('[0-9٠-٩]'))],
                      textInputAction: TextInputAction.done,
                      maxLength: 2,
                      textAlign: TextAlign.center,
                      style: disp(short ? 20 : 24, h: 1.2),
                      onChanged: _typed,
                      onTapOutside: (_) => _focus.unfocus(),
                      decoration: fieldLook(app, '', pad: short ? 2 : 6),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Semantics(
                    liveRegion: bad,
                    child: FitText(
                      t('اكتب عمرا من 2 إلى 18', 'Type an age from 2 to 18'),
                      lines: 2,
                      max: 17,
                      min: 9,
                      style: (z) => txt(z, h: 1.25, color: bad ? const Color(0xFFB3261E) : mute, w: bad ? FontWeight.w600 : FontWeight.w400),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        Row(children: [for (var a = 3; a < 8; a++) chip(s.num(a), !_other && s.age == a, () => _pick(a))]),
        Row(children: [for (var a = 8; a < 11; a++) chip(s.num(a), !_other && s.age == a, () => _pick(a)), chip(t('مخصص', 'Other'), _other, _custom, flex: 2)]),
      ],
    );
  }
}
