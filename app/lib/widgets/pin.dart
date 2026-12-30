import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../core/app.dart';
import '../core/theme.dart';
import 'kid.dart';

/// Large number keys, used to set and to enter the parents' code.
class PinPad extends StatelessWidget {
  const PinPad({super.key, required this.value, required this.onChanged, this.length = 4, this.hidden = true});
  final String value;
  final ValueChanged<String> onChanged;
  final int length;
  final bool hidden;
  @override
  Widget build(BuildContext context) {
    final app = App.of(context), w = app.world;
    Widget key(String k) => Expanded(
      child: Padding(
        padding: const EdgeInsets.all(5),
        child: k.isEmpty
            ? const SizedBox(height: 58)
            : Press(
                label: k == '<' ? app.t('مسح', 'Delete') : k,
                onTap: () => onChanged(k == '<' ? (value.isEmpty ? '' : value.substring(0, value.length - 1)) : (value.length < length ? value + k : value)),
                child: Container(
                  height: 58,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: w.bg1, borderRadius: BorderRadius.circular(18)),
                  child: k == '<' ? const Icon(Icons.backspace_outlined, color: ink) : Text(app.store.num(k), style: disp(26)),
                ),
              ),
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          textDirection: TextDirection.ltr,
          children: [
            for (var i = 0; i < length; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                margin: const EdgeInsets.symmetric(horizontal: 7),
                width: hidden ? 22 : 40,
                height: hidden ? 22 : 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: hidden && i < value.length ? w.pri : Colors.white,
                  border: Border.all(color: w.pri, width: 3),
                ),
                child: !hidden && i < value.length ? Text(app.store.num(value[i]), style: disp(20, h: 1.1)) : null,
              ),
          ],
        ),
        const SizedBox(height: 14),
        for (final r in const [
          ['1', '2', '3'],
          ['4', '5', '6'],
          ['7', '8', '9'],
          ['', '0', '<'],
        ])
          Row(textDirection: TextDirection.ltr, children: [for (final k in r) key(k)]),
      ],
    );
  }
}

/// Asks for the parents' code. True when it is right, or when the parents go without one.
Future<bool> askParents(BuildContext context) async {
  if (!App.read(context).store.asksPin) return true;
  return await showDialog<bool>(context: context, barrierColor: ink.withValues(alpha: .55), builder: (_) => const _PinDialog()) ?? false;
}

/// A place that a child leaves with the parents' code: stories, games and printables.
class ParentsLeave extends StatelessWidget {
  const ParentsLeave({super.key, required this.child, this.on = true});
  final Widget child;
  final bool on;
  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !on || !App.of(context).store.asksPin,
    onPopInvokedWithResult: (did, _) async {
      if (!did && await askParents(context) && context.mounted) Navigator.pop(context);
    },
    child: child,
  );
}

class _PinDialog extends StatefulWidget {
  const _PinDialog();
  @override
  State<_PinDialog> createState() => _PinDialogState();
}

class _PinDialogState extends State<_PinDialog> {
  String _v = '';
  bool _wrong = false, _forgot = false;
  // a question a young child can't answer, for a parent who forgot the code
  final int _a = 12 + Random().nextInt(7), _b = 6 + Random().nextInt(4);

  void _change(String v) {
    final app = App.read(context), want = _forgot ? '${_a * _b}' : app.store.pin!;
    setState(() {
      _v = v;
      _wrong = false;
    });
    if (v.length < want.length) return;
    if (v == want) {
      if (_forgot) app.store.pin = null;
      Navigator.pop(context, true);
    } else {
      setState(() {
        _v = '';
        _wrong = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = App.of(context), t = app.t, want = _forgot ? '${_a * _b}'.length : 4;
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: Column560(
        max: 380,
        child: Panel(
          edge: app.world.acc,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Image.asset(img('n/ic-parents'), width: 46, height: 46),
                    const SizedBox(width: 10),
                    Expanded(child: Text(t('للوالدين', 'For parents'), style: disp(22))),
                    RoundPic(picture: 'r/ui-back', label: t('رجوع', 'Back'), size: 48, flip: app.store.isAr, onTap: () => Navigator.pop(context, false)),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  _wrong
                      ? t('ليس صحيحا، جرب مرة أخرى', 'Not right, try again')
                      : _forgot
                      ? t('كم يساوي ${app.store.num(_a)} × ${app.store.num(_b)}؟ بعدها تضعون رمزا جديدا.', 'What is $_a × $_b? Then you can set a new code.')
                      : t('أدخلوا الرمز السري', 'Enter the code'),
                  textAlign: TextAlign.center,
                  style: txt(15, color: _wrong ? const Color(0xFFB3261E) : mute),
                ),
                const SizedBox(height: 14),
                PinPad(value: _v, onChanged: _change, length: want, hidden: !_forgot),
                if (!_forgot)
                  TextButton(
                    onPressed: () => setState(() {
                      _forgot = true;
                      _v = '';
                      _wrong = false;
                    }),
                    child: Text(
                      t('نسيت الرمز', 'Forgot the code'),
                      style: txt(14, color: app.world.pri, w: FontWeight.w600),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
