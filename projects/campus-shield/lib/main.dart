import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'learning.dart';

const ink = Color(0xff102b27);
const muted = Color(0xff4e635d);
const canvas = Color(0xfff2f6f3);
const green = Color(0xff176047);
const lime = Color(0xffd3f377);
const line = Color(0xffdae5de);

void main() => runApp(const CampusShield());

class CampusShield extends StatelessWidget {
  const CampusShield({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'درع الجامعة',
      locale: const Locale('ar', 'IQ'),
      supportedLocales: const [Locale('ar', 'IQ')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: green),
        scaffoldBackgroundColor: canvas,
        appBarTheme: const AppBarTheme(
          backgroundColor: canvas,
          foregroundColor: ink,
        ),
        textTheme: const TextTheme(
          headlineLarge: TextStyle(
            fontSize: 36,
            fontWeight: FontWeight.w800,
            height: 1.06,
          ),
          headlineSmall: TextStyle(fontSize: 23, fontWeight: FontWeight.w800),
          titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          bodyMedium: TextStyle(fontSize: 15, height: 1.45),
        ).apply(bodyColor: ink, displayColor: ink),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: green,
            foregroundColor: Colors.white,
            minimumSize: const Size(0, 50),
          ),
        ),
      ),
      home: const Dashboard(),
    );
  }
}

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  int tab = 0;
  int? best;
  final read = <int>{};
  final completed = <int>{};
  final personalHabits = <String>[];

  Future<void> openQuiz() async {
    final score = await Navigator.of(context)
        .push<int>(MaterialPageRoute(builder: (_) => const QuizScreen()));
    if (!mounted || score == null) return;
    if (best == null || score > best!) setState(() => best = score);
  }

  Future<void> openLesson(int index) async {
    final finished = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => LessonScreen(lesson: lessons[index])),
    );
    if (mounted && finished == true) setState(() => read.add(index));
  }

  Future<void> addHabit() async {
    final result = await showDialog<String>(
      context: context,
      builder: (_) => const AddHabitDialog(),
    );
    if (mounted && result != null) setState(() => personalHabits.add(result));
  }

  @override
  Widget build(BuildContext context) {
    final allHabits = [...habits, ...personalHabits];
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.verified_user_rounded, color: green),
            SizedBox(width: 9),
            Text(
              'درع الجامعة',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 20),
            ),
          ],
        ),
      ),
      body: switch (tab) {
        0 => PageBody(
          children: [
            Panel(
              dark: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.school_outlined, color: lime, size: 20),
                      SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'الأمن السيبراني للطلبة',
                          style: TextStyle(
                            color: lime,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 23),
                  Text(
                    'خلّي حساباتك\nبأمان',
                    style: Theme.of(context).textTheme.headlineLarge!
                        .copyWith(color: Colors.white),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'تعلّم شلون تحمي حسابك الجامعي وموبايلك وملفاتك.',
                    style: TextStyle(
                      color: Color(0xffd5e7df),
                      fontSize: 15,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 22),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: lime,
                      foregroundColor: ink,
                    ),
                    onPressed: openQuiz,
                    icon: const Icon(Icons.arrow_forward_rounded),
                    label: const Text('جرّب الاختبار'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Panel(
              child: Row(
                children: [
                  Expanded(
                    child: Metric(
                      value: '${read.length}/${lessons.length}',
                      label: 'دروس قريتها',
                    ),
                  ),
                  Expanded(
                    child: Metric(
                      value: '${completed.length}/${allHabits.length}',
                      label: 'عادات كمّلتها',
                    ),
                  ),
                  Expanded(
                    child: Metric(
                      value: best == null ? '–' : '$best/${questions.length}',
                      label: 'أعلى نتيجة',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            const SectionTitle('ابدأ التعلّم', 'اختار درس حتى تبدي.'),
            for (var i = 0; i < lessons.length; i++) lessonTile(i),
          ],
        ),
        1 => PageBody(
          children: [
            const SectionTitle(
              'الدروس',
              'ثلاث دروس عن مواقف تصير ويّاك بالجامعة.',
            ),
            for (var i = 0; i < lessons.length; i++) lessonTile(i),
          ],
        ),
        _ => PageBody(
          children: [
            const SectionTitle(
              'قائمة عاداتي',
              'تابع العادات اللي تساعدك تبقى بأمان.',
            ),
            Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'كمّلت ${completed.length} من ${allHabits.length}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  LinearProgressIndicator(
                    value: completed.length / allHabits.length,
                    borderRadius: BorderRadius.circular(8),
                    minHeight: 8,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            for (var i = 0; i < allHabits.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  clipBehavior: Clip.antiAlias,
                  child: CheckboxListTile(
                    title: Text(allHabits[i]),
                    value: completed.contains(i),
                    onChanged: (checked) => setState(() {
                      if (checked == true) {
                        completed.add(i);
                      } else {
                        completed.remove(i);
                      }
                    }),
                  ),
                ),
              ),
            const SizedBox(height: 6),
            OutlinedButton.icon(
              onPressed: addHabit,
              icon: const Icon(Icons.add),
              label: const Text('ضيف عادة خاصة بيك'),
            ),
          ],
        ),
      },
      bottomNavigationBar: NavigationBar(
        backgroundColor: Colors.white,
        selectedIndex: tab,
        onDestinationSelected: (index) => setState(() => tab = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.space_dashboard_outlined),
            label: 'الرئيسية',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            label: 'الدروس',
          ),
          NavigationDestination(
            icon: Icon(Icons.checklist_rounded),
            label: 'عاداتي',
          ),
        ],
      ),
    );
  }

  Widget lessonTile(int index) {
    final lesson = lessons[index];
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: line),
          borderRadius: BorderRadius.circular(16),
        ),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 5,
          ),
          leading: DecoratedBox(
            decoration: BoxDecoration(
              color: canvas,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Icon(lesson.icon, color: green),
            ),
          ),
          title: Text(
            lesson.title,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          subtitle: Text(lesson.subtitle, style: const TextStyle(color: muted)),
          trailing: Icon(
            read.contains(index)
                ? Icons.check_circle_rounded
                : Icons.chevron_right,
            color: green,
          ),
          onTap: () => openLesson(index),
        ),
      ),
    );
  }
}

class AddHabitDialog extends StatefulWidget {
  const AddHabitDialog({super.key});

  @override
  State<AddHabitDialog> createState() => _AddHabitDialogState();
}

class _AddHabitDialogState extends State<AddHabitDialog> {
  final controller = TextEditingController();
  String? error;

  void save() {
    final text = controller.text.trim();
    if (text.isEmpty) {
      setState(() => error = 'اكتب عادة بالأول.');
      return;
    }
    Navigator.pop(context, text);
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('ضيف عادة خاصة بيك'),
    content: TextField(
      controller: controller,
      autofocus: true,
      maxLength: 60,
      textCapitalization: TextCapitalization.sentences,
      textInputAction: TextInputAction.done,
      onSubmitted: (_) => save(),
      onChanged: (_) {
        if (error != null) setState(() => error = null);
      },
      decoration: InputDecoration(
        labelText: 'العادة',
        errorText: error,
        hintText: 'أراجع خيارات استرجاع حسابي',
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('إلغاء'),
      ),
      ElevatedButton(onPressed: save, child: const Text('ضيف العادة')),
    ],
  );
}

class LessonScreen extends StatelessWidget {
  const LessonScreen({super.key, required this.lesson});
  final Lesson lesson;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('الدرس')),
    body: PageBody(
      children: [
        Panel(
          dark: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(lesson.icon, color: lime, size: 34),
              const SizedBox(height: 15),
              Text(
                lesson.title,
                style: Theme.of(context).textTheme.headlineLarge!
                    .copyWith(color: Colors.white),
              ),
              const SizedBox(height: 8),
              Text(
                lesson.subtitle,
                style: const TextStyle(color: Color(0xffd5e7df)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const SectionTitle('موقف من الجامعة', ''),
        Panel(child: Text(lesson.example)),
        const SizedBox(height: 18),
        const SectionTitle('شنو تسوي؟', ''),
        for (final step in lesson.steps)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Panel(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.check_circle_outline, color: green),
                  const SizedBox(width: 12),
                  Expanded(child: Text(step)),
                ],
              ),
            ),
          ),
        const SizedBox(height: 10),
        FilledButton.icon(
          onPressed: () => Navigator.pop(context, true),
          icon: const Icon(Icons.check),
          label: const Text('كمّلت قراءة الدرس'),
        ),
      ],
    ),
  );
}

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int index = 0;
  int? answer;
  int score = 0;
  bool finished = false;

  void selectAnswer(int choice) {
    // Once an answer is set, ignore any repeated selection.
    if (answer != null) return;
    setState(() {
      answer = choice;
      // Each question can contribute at most one point.
      if (choice == questions[index].correct) score++;
    });
  }

  void advance() {
    setState(() {
      if (index == questions.length - 1) {
        finished = true;
      } else {
        index++;
        answer = null;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final question = questions[index];
    return PopScope<int>(
      canPop: !finished,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && finished) saveAndClose();
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('اختبار الجامعة')),
        body: PageBody(
          children: finished
              ? [
                  Panel(
                    dark: true,
                    child: Column(
                      children: [
                        const Icon(
                          Icons.emoji_events_outlined,
                          color: lime,
                          size: 46,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          '$score / ${questions.length}',
                          style: Theme.of(context).textTheme.headlineLarge!
                              .copyWith(color: Colors.white),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'كمّلت الاختبار',
                          style: TextStyle(color: lime, fontSize: 19),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: saveAndClose,
                    child: const Text('ارجع للرئيسية'),
                  ),
                ]
              : [
                  Text(
                    'السؤال ${index + 1} من ${questions.length}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 10),
                  LinearProgressIndicator(
                    value: (index + 1) / questions.length,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    question.prompt,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 18),
                  for (var i = 0; i < question.options.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 9),
                      child: OutlinedButton(
                        onPressed: answer == null
                            ? () => selectAnswer(i)
                            : null,
                        style: OutlinedButton.styleFrom(
                          backgroundColor: Colors.white,
                          disabledBackgroundColor: answer == i
                              ? (i == question.correct
                                    ? const Color(0xffd8f2e3)
                                    : const Color(0xffffeee5))
                              : Colors.white,
                          disabledForegroundColor: ink,
                          minimumSize: const Size(0, 54),
                          alignment: AlignmentDirectional.centerStart,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                        ),
                        child: Text(question.options[i]),
                      ),
                    ),
                  if (answer != null) ...[
                    const SizedBox(height: 8),
                    Panel(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            answer == question.correct
                                ? 'إجابة صحيحة'
                                : 'خلّينا نشوف الجواب',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 5),
                          Text(question.explanation),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: advance,
                      child: Text(
                        index == questions.length - 1
                            ? 'شوف النتيجة'
                            : 'السؤال الجاي',
                      ),
                    ),
                  ],
                ],
        ),
      ),
    );
  }

  void saveAndClose() {
    Navigator.of(context).pop(score);
  }
}

class PageBody extends StatelessWidget {
  const PageBody({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 590),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
          children: children,
        ),
      ),
    ),
  );
}

class Panel extends StatelessWidget {
  const Panel({super.key, required this.child, this.dark = false});
  final Widget child;
  final bool dark;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: dark ? ink : Colors.white,
      gradient: dark
          ? const LinearGradient(
              colors: [ink, Color(0xff155540)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            )
          : null,
      border: dark ? null : Border.all(color: line),
      borderRadius: BorderRadius.circular(dark ? 24 : 16),
    ),
    child: child,
  );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, this.subtitle, {super.key});
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.headlineSmall),
        if (subtitle.isNotEmpty)
          Text(subtitle, style: const TextStyle(color: muted)),
      ],
    ),
  );
}

class Metric extends StatelessWidget {
  const Metric({super.key, required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text(value, style: Theme.of(context).textTheme.headlineSmall),
      Text(
        label,
        textAlign: TextAlign.center,
        style: const TextStyle(color: muted, fontSize: 12, height: 1.1),
      ),
    ],
  );
}
