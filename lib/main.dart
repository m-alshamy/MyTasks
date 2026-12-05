import 'package:flutter/material.dart';

void main() => runApp(const MyApp());

// ───────────────────────── التطبيق الرئيسي ─────────────────────────
class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  ThemeMode _mode = ThemeMode.light;

  void _toggleTheme() {
    setState(() {
      _mode = _mode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'مهامي',
      themeMode: _mode,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.teal,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.teal,
        brightness: Brightness.dark,
      ),
      // جعل التطبيق بالكامل من اليمين لليسار
      builder: (context, child) =>
          Directionality(textDirection: TextDirection.rtl, child: child!),
      home: HomePage(
        isDark: _mode == ThemeMode.dark,
        onToggleTheme: _toggleTheme,
      ),
    );
  }
}

// ───────────────────────── النموذج ─────────────────────────
class Task {
  Task(this.title, {this.done = false});
  String title;
  bool done;
}

enum TaskFilter { all, active, done }

// ───────────────────────── الصفحة الرئيسية ─────────────────────────
class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    required this.isDark,
    required this.onToggleTheme,
  });

  final bool isDark;
  final VoidCallback onToggleTheme;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final List<Task> _tasks = [
    Task('مرحباً بك في تطبيق مهامي'),
    Task('اسحب المهمة لحذفها'),
    Task('اضغط على المهمة لإكمالها', done: true),
  ];
  TaskFilter _filter = TaskFilter.all;

  List<Task> get _visible {
    switch (_filter) {
      case TaskFilter.active:
        return _tasks.where((t) => !t.done).toList();
      case TaskFilter.done:
        return _tasks.where((t) => t.done).toList();
      case TaskFilter.all:
        return _tasks;
    }
  }

  int get _doneCount => _tasks.where((t) => t.done).length;

  Future<void> _showTaskDialog({Task? editing}) async {
    final controller = TextEditingController(text: editing?.title ?? '');
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: Text(editing == null ? 'مهمة جديدة' : 'تعديل المهمة'),
          content: TextField(
            controller: controller,
            autofocus: true,
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(
              hintText: 'اكتب المهمة هنا...',
              border: OutlineInputBorder(),
            ),
            onSubmitted: (v) => Navigator.pop(ctx, v),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, controller.text),
              child: const Text('حفظ'),
            ),
          ],
        ),
      ),
    );
    controller.dispose();

    final text = result?.trim() ?? '';
    if (text.isEmpty) return;

    setState(() {
      if (editing == null) {
        _tasks.insert(0, Task(text));
      } else {
        editing.title = text;
      }
    });
  }

  void _removeTask(Task task) {
    final index = _tasks.indexOf(task);
    setState(() => _tasks.remove(task));

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('تم حذف المهمة'),
          action: SnackBarAction(
            label: 'تراجع',
            onPressed: () => setState(() => _tasks.insert(index, task)),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final progress = _tasks.isEmpty ? 0.0 : _doneCount / _tasks.length;
    final list = _visible;

    return Scaffold(
      appBar: AppBar(
        title: const Text('مهامي'),
        actions: [
          IconButton(
            tooltip: 'تغيير المظهر',
            icon: Icon(widget.isDark ? Icons.light_mode : Icons.dark_mode),
            onPressed: widget.onToggleTheme,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showTaskDialog(),
        icon: const Icon(Icons.add),
        label: const Text('إضافة'),
      ),
      // ─── التذييل (Footer) ───
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(
            'developed by elshami',
            textAlign: TextAlign.center,
            textDirection: TextDirection.ltr,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: scheme.outline,
                  letterSpacing: 0.5,
                ),
          ),
        ),
      ),
      body: Column(
        children: [
          // بطاقة التقدم
          Card(
            margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            color: scheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'أنجزت $_doneCount من ${_tasks.length}',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: scheme.onPrimaryContainer,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 10,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // الفلاتر
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<TaskFilter>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: TaskFilter.all, label: Text('الكل')),
                  ButtonSegment(value: TaskFilter.active, label: Text('الجارية')),
                  ButtonSegment(value: TaskFilter.done, label: Text('المكتملة')),
                ],
                selected: {_filter},
                onSelectionChanged: (s) => setState(() => _filter = s.first),
              ),
            ),
          ),
          const SizedBox(height: 8),

          // القائمة
          Expanded(
            child: list.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.inbox_outlined,
                            size: 72, color: scheme.outline),
                        const SizedBox(height: 8),
                        Text('لا توجد مهام هنا',
                            style: TextStyle(color: scheme.outline)),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 88),
                    itemCount: list.length,
                    itemBuilder: (context, i) {
                      final task = list[i];
                      return Dismissible(
                        key: ObjectKey(task),
                        background: Container(
                          color: scheme.errorContainer,
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: Icon(Icons.delete,
                              color: scheme.onErrorContainer),
                        ),
                        secondaryBackground: Container(
                          color: scheme.errorContainer,
                          alignment: Alignment.centerLeft,
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: Icon(Icons.delete,
                              color: scheme.onErrorContainer),
                        ),
                        onDismissed: (_) => _removeTask(task),
                        child: ListTile(
                          leading: Checkbox(
                            value: task.done,
                            onChanged: (v) =>
                                setState(() => task.done = v ?? false),
                          ),
                          title: Text(
                            task.title,
                            style: TextStyle(
                              decoration:
                                  task.done ? TextDecoration.lineThrough : null,
                              color: task.done ? scheme.outline : null,
                            ),
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.edit_outlined),
                            onPressed: () => _showTaskDialog(editing: task),
                          ),
                          onTap: () => setState(() => task.done = !task.done),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}