import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';
import 'core.dart';
import 'scene.dart';

class LessonPage extends StatefulWidget {
  const LessonPage({super.key});
  @override
  State<LessonPage> createState() => _LessonPageState();
}

class _LessonPageState extends State<LessonPage> {
  int cur = 1, tab = 0;
  @override
  Widget build(BuildContext context) {
    final l = lessons[cur];
    const tabs = ['الشرح', 'اختبر نفسك', 'لعبة الدرس'];
    final mainCol = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text('الثالث الإعدادي  ›  ${l.unit}  ›  ${l.title}', style: sans(15, c: Colors.white70)),
      const SizedBox(height: 14),
      Reveal(key: ValueKey('v$cur'), child: LessonPlayer(key: ValueKey(l.title), id: l.videoId)),
      const SizedBox(height: 22),
      Text(l.title, style: disp(34, c: C.cream)),
      const SizedBox(height: 14),
      Wrap(spacing: 10, runSpacing: 10, children: [
        for (var i = 0; i < tabs.length; i++) _TabChip(tabs[i], i == tab, () => setState(() => tab = i)),
      ]),
      const SizedBox(height: 18),
      AnimatedSwitcher(
        duration: const Duration(milliseconds: 350),
        transitionBuilder: (c, a) => FadeTransition(
          opacity: a,
          child: SlideTransition(position: Tween<Offset>(begin: const Offset(0, .04), end: Offset.zero).animate(a), child: c),
        ),
        child: KeyedSubtree(
          key: ValueKey('$cur-$tab'),
          child: tab == 0 ? _Explain(l) : (tab == 1 ? QuizView(l) : const _Game()),
        ),
      ),
    ]);

    final side = Box(
      pad: 20,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text('محتوى الوحدة', style: disp(22)),
        const SizedBox(height: 14),
        for (var i = 0; i < lessons.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Lift(
              dy: -2,
              onTap: () => setState(() {
                cur = i;
                tab = 0;
              }),
              builder: (h) => AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: i == cur ? C.ink : (h ? C.cream : Colors.transparent),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(children: [
                  Icon(i == cur ? Icons.play_circle_fill : Icons.circle_outlined, color: i == cur ? C.amber : C.brown),
                  const SizedBox(width: 12),
                  Expanded(child: AText(lessons[i].title, sans(16, w: FontWeight.w700, c: i == cur ? Colors.white : C.ink))),
                ]),
              ),
            ),
          ),
      ]),
    );

    return Shell(
      child: narrow(context)
          ? Column(children: [mainCol, const SizedBox(height: 24), side])
          : Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(child: mainCol),
              const SizedBox(width: 28),
              SizedBox(width: 320, child: side),
            ]),
    );
  }
}

class _TabChip extends StatelessWidget {
  final String t;
  final bool sel;
  final VoidCallback on;
  const _TabChip(this.t, this.sel, this.on);
  @override
  Widget build(BuildContext context) => Lift(
        dy: -2,
        onTap: on,
        builder: (h) => AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 11),
          decoration: BoxDecoration(
            color: sel ? C.ink : (h ? C.line : Colors.white),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: sel ? C.ink : C.line),
          ),
          child: AText(t, sans(15, w: FontWeight.w700, c: sel ? Colors.white : C.ink)),
        ),
      );
}

class LessonPlayer extends StatefulWidget {
  final String id;
  const LessonPlayer({super.key, required this.id});
  @override
  State<LessonPlayer> createState() => _LessonPlayerState();
}

class _LessonPlayerState extends State<LessonPlayer> {
  YoutubePlayerController? c;
  @override
  void initState() {
    super.initState();
    if (widget.id.isNotEmpty) c = YoutubePlayerController.fromVideoId(videoId: widget.id, autoPlay: false);
  }

  @override
  void dispose() {
    c?.close();
    super.dispose();
  }

  Widget _placeholder() => Stack(fit: StackFit.expand, children: [
        Image.asset('assets/images/teacher.jpg', fit: BoxFit.cover, opacity: const AlwaysStoppedAnimation(.35)),
        Container(color: C.ink.withAlpha(150)),
        Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Float(
              amp: 6,
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: const BoxDecoration(color: C.amber, shape: BoxShape.circle),
                child: const Icon(Icons.play_arrow_rounded, size: 44, color: C.ink),
              ),
            ),
            const SizedBox(height: 14),
            Text('فيديو الدرس يظهر هنا — أضف معرّف يوتيوب في videoId',
                textAlign: TextAlign.center, style: sans(15, w: FontWeight.w700, c: Colors.white)),
          ]),
        ),
      ]);

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: AspectRatio(aspectRatio: 16 / 9, child: c != null ? YoutubePlayer(controller: c!) : _placeholder()),
      );
}

class _Explain extends StatelessWidget {
  final Lesson l;
  const _Explain(this.l);
  @override
  Widget build(BuildContext context) => Box(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('ملخص الدرس', style: disp(24)),
          const SizedBox(height: 12),
          Text(l.summary, style: body(18)),
        ]),
      );
}

class _Game extends StatelessWidget {
  const _Game();
  @override
  Widget build(BuildContext context) => Box(
        child: Column(children: [
          Float(child: const Icon(Icons.sports_esports_outlined, size: 64, color: C.amber)),
          const SizedBox(height: 12),
          Text('لعبة هذا الدرس قيد التجهيز', style: disp(24)),
          const SizedBox(height: 6),
          Text('هنا ستظهر ألعاب مثل مطابقة الكلمات وترتيب الجمل.', textAlign: TextAlign.center, style: sans(16, c: C.muted)),
        ]),
      );
}

class QuizView extends StatefulWidget {
  final Lesson l;
  const QuizView(this.l, {super.key});
  @override
  State<QuizView> createState() => _QuizViewState();
}

class _QuizViewState extends State<QuizView> {
  int i = 0, score = 0;
  int? pick;
  bool done = false;

  Widget _opt(Q q, int k) {
    final answered = pick != null;
    final right = k == q.a;
    Color bg = Colors.white, bd = C.line;
    IconData? ic;
    if (answered && right) {
      bg = const Color(0xFFE4F3E9);
      bd = C.green;
      ic = Icons.check_circle;
    } else if (answered && pick == k) {
      bg = const Color(0xFFFBE6E2);
      bd = C.red;
      ic = Icons.cancel;
    }
    return Lift(
      dy: answered ? 0 : -2,
      onTap: answered
          ? null
          : () => setState(() {
                pick = k;
                if (right) score++;
              }),
      builder: (h) => AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: (h && !answered) ? C.amber : bd, width: 1.6),
        ),
        child: Row(children: [
          Expanded(child: Text(q.o[k], style: sans(17, w: FontWeight.w700))),
          AnimatedScale(
            scale: ic == null ? 0 : 1,
            duration: const Duration(milliseconds: 400),
            curve: Curves.elasticOut,
            child: Icon(ic ?? Icons.check_circle, color: right ? C.green : C.red),
          ),
        ]),
      ),
    );
  }

  void _next() {
    final total = widget.l.quiz.length;
    if (i == total - 1) {
      app.finish(Result(widget.l.title, score, total));
      setState(() => done = true);
    } else {
      setState(() {
        i++;
        pick = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final qs = widget.l.quiz;
    if (qs.isEmpty) return Box(child: Text('اختبار هذا الدرس سيُضاف قريبًا.', style: sans(17, c: C.muted)));
    if (done) {
      final r = score / qs.length;
      return Box(
        child: Column(children: [
          Stamp(r >= .6 ? 'تم حل القضية' : 'أعد التحقيق', color: r >= .6 ? C.green : thread),
          const SizedBox(height: 22),
          AnimRing(
            v: r,
            size: 170,
            fg: r >= .6 ? C.green : C.amber,
            child: Text('$score/${qs.length}', style: disp(38, w: FontWeight.w900)),
          ),
          const SizedBox(height: 18),
          Text(r == 1 ? 'ممتاز! درجة كاملة' : (r >= .6 ? 'أحسنت! أنت على الطريق الصحيح' : 'حاول مرة أخرى بعد مراجعة الشرح'), style: disp(26)),
          const SizedBox(height: 6),
          Text('+${score * 10} نقطة خبرة', style: sans(17, w: FontWeight.w700, c: C.brown)),
          const SizedBox(height: 22),
          Wrap(alignment: WrapAlignment.center, spacing: 12, runSpacing: 12, children: [
            Btn('أعد الاختبار', () => setState(() {
                  i = 0;
                  score = 0;
                  pick = null;
                  done = false;
                })),
            Btn('إنجازاتي', () => context.go('/achievements'), outline: true),
          ]),
        ]),
      );
    }
    final q = qs[i];
    return Box(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Text('سؤال ${i + 1} من ${qs.length}', style: sans(15, w: FontWeight.w700, c: C.muted)),
          const Spacer(),
          Text('$score نقطة', style: sans(15, w: FontWeight.w700, c: C.brown)),
        ]),
        const SizedBox(height: 10),
        AnimBar(i / qs.length),
        const SizedBox(height: 24),
        Text(q.q, style: disp(26)),
        const SizedBox(height: 20),
        for (var k = 0; k < q.o.length; k++) Padding(padding: const EdgeInsets.only(bottom: 10), child: _opt(q, k)),
        const SizedBox(height: 10),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: AnimatedOpacity(
            opacity: pick == null ? 0 : 1,
            duration: const Duration(milliseconds: 300),
            child: IgnorePointer(ignoring: pick == null, child: Btn(i == qs.length - 1 ? 'عرض النتيجة' : 'التالي', _next)),
          ),
        ),
      ]),
    );
  }
}
