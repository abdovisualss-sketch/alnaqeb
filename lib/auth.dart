import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'core.dart';
import 'scene.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});
  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  bool signup = true;
  final _k = GlobalKey<FormState>();
  String name = '', grade = 'الثالث الإعدادي';

  InputDecoration _dec(String l, IconData i) {
    OutlineInputBorder b(Color c, [double w = 1]) =>
        OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: c, width: w));
    return InputDecoration(
      labelText: l,
      labelStyle: sans(15, c: C.muted),
      prefixIcon: Icon(i, color: C.brown),
      filled: true,
      fillColor: Colors.white,
      border: b(C.line),
      enabledBorder: b(C.line),
      focusedBorder: b(C.amber, 2),
    );
  }

  Widget _f(String label, IconData ic, {bool obscure = false, bool ltr = false, ValueChanged<String>? on}) => TextFormField(
        obscureText: obscure,
        textDirection: ltr ? TextDirection.ltr : null,
        keyboardType: ltr ? TextInputType.phone : null,
        onChanged: on,
        validator: (v) => (v == null || v.trim().isEmpty) ? 'مطلوب' : null,
        style: sans(16, w: FontWeight.w700),
        decoration: _dec(label, ic),
      );

  void _submit() {
    if (_k.currentState!.validate()) {
      app.login(signup && name.trim().isNotEmpty ? name.trim() : 'طالبنا', signup ? grade : null);
      context.go('/profile');
    }
  }

  Widget _form() => Form(
        key: _k,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Reveal(child: Text(signup ? 'إنشاء حساب جديد' : 'أهلًا بعودتك', style: disp(36))),
          const SizedBox(height: 8),
          Reveal(
            delay: 80,
            child: Text(signup ? 'سجّل بياناتك لنحفظ تقدّمك وإنجازاتك.' : 'سجّل دخولك وكمّل من حيث وقفت.', style: sans(17, c: C.muted)),
          ),
          const SizedBox(height: 26),
          _Seg(signup, (v) => setState(() => signup = v)),
          const SizedBox(height: 22),
          AnimatedSize(
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: signup
                ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    _f('الاسم بالكامل', Icons.person_outline, on: (v) => name = v),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      value: grade,
                      items: [for (final g in grades) DropdownMenuItem(value: g, child: Text(g, style: sans(16, w: FontWeight.w700)))],
                      onChanged: (v) => setState(() => grade = v!),
                      decoration: _dec('الصف الدراسي', Icons.school_outlined),
                    ),
                    const SizedBox(height: 14),
                  ])
                : const SizedBox(width: double.infinity),
          ),
          _f('رقم الهاتف', Icons.phone_outlined, ltr: true),
          const SizedBox(height: 14),
          _f('كلمة المرور', Icons.lock_outline, obscure: true),
          const SizedBox(height: 26),
          Btn(signup ? 'إنشاء الحساب' : 'تسجيل الدخول', _submit),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final n = narrow(context);
    final top = Row(children: [
      Lift(dy: -2, onTap: () => context.go('/'), builder: (_) => Image.asset('assets/images/logo_dark.png', height: 52)),
      const Spacer(),
      Lift(dy: -2, onTap: () => context.go('/'), builder: (h) => AText('الرجوع للرئيسية', sans(15, w: FontWeight.w700, c: h ? C.brown : C.muted))),
    ]);
    final side = SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(n ? 24 : 40),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [top, const SizedBox(height: 36), _form()]),
          ),
        ),
      ),
    );
    return Scaffold(
      backgroundColor: C.cream,
      body: n ? side : Row(children: [Expanded(flex: 5, child: side), const Expanded(flex: 4, child: _Brand())]),
    );
  }
}

class _Seg extends StatelessWidget {
  final bool signup;
  final ValueChanged<bool> on;
  const _Seg(this.signup, this.on);
  Widget _t(String l, bool v) => Expanded(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => on(v),
          child: SizedBox(height: 46, child: Center(child: AText(l, sans(15, w: FontWeight.w700, c: signup == v ? Colors.white : C.ink)))),
        ),
      );
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(color: C.line, borderRadius: BorderRadius.circular(40)),
        child: Stack(children: [
          AnimatedAlign(
            alignment: signup ? Alignment.centerRight : Alignment.centerLeft,
            duration: const Duration(milliseconds: 320),
            curve: Curves.easeOutCubic,
            child: FractionallySizedBox(
              widthFactor: .5,
              child: Container(height: 46, decoration: BoxDecoration(color: C.ink, borderRadius: BorderRadius.circular(40))),
            ),
          ),
          Row(children: [_t('حساب جديد', true), _t('تسجيل الدخول', false)]),
        ]),
      );
}

class _Threads extends CustomPainter {
  const _Threads();
  @override
  void paint(Canvas c, Size s) {
    final pts = [Offset(0, s.height * .2), Offset(s.width * .65, s.height * .36), Offset(s.width * .25, s.height * .52), Offset(s.width, s.height * .12)];
    final p = Paint()
      ..strokeWidth = 2
      ..color = thread;
    for (var i = 0; i < pts.length - 1; i++) {
      c.drawLine(pts[i], pts[i + 1], p);
      c.drawCircle(pts[i + 1], 6, p);
    }
  }

  @override
  bool shouldRepaint(_Threads old) => false;
}

class _Brand extends StatelessWidget {
  const _Brand();
  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.all(16),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(color: C.ink, borderRadius: BorderRadius.circular(36)),
        child: Stack(fit: StackFit.expand, children: [
          Image.asset('assets/images/teacher.jpg', fit: BoxFit.cover, opacity: const AlwaysStoppedAnimation(.3)),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [C.ink.withAlpha(120), C.ink]),
            ),
          ),
          const CustomPaint(painter: _Threads()),
          const FlyingPapers(),
          Padding(
            padding: const EdgeInsets.all(48),
            child: Column(mainAxisAlignment: MainAxisAlignment.end, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Image.asset('assets/images/logo_light.png', height: 90),
              const SizedBox(height: 24),
              Text('رحلتك مع العربية تبدأ من هنا', style: disp(36, w: FontWeight.w900, c: Colors.white)),
              const SizedBox(height: 14),
              Text('دروس مرتبة، اختبار بعد كل درس، وشارات تحفّزك تكمّل.', style: sans(18, c: Colors.white70, h: 1.8)),
            ]),
          ),
        ]),
      );
}
