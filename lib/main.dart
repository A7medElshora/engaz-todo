import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:audioplayers/audioplayers.dart';
import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:home_widget/home_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = true;
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
  };
  runApp(const EngazApp());
}

const String kCopyright = 'ENG/AhmedElshora';
const String kWidgetProviderName = 'TodoWidgetProvider';

class EngazApp extends StatelessWidget {
  const EngazApp({super.key});

  @override
  Widget build(BuildContext context) {
    final baseTheme = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF7C4DFF),
        brightness: Brightness.dark,
        primary: const Color(0xFF8B5CF6),
        secondary: const Color(0xFF10B981),
        surface: const Color(0xFF131126),
      ),
      scaffoldBackgroundColor: const Color(0xFF0B0A16),
    );

    return MaterialApp(
      title: 'إنجاز - Engaz',
      debugShowCheckedModeBanner: false,
      theme: baseTheme.copyWith(
        textTheme: GoogleFonts.cairoTextTheme(baseTheme.textTheme),
      ),
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: const SplashScreen(),
    );
  }
}

// =========================
// MODELS
// =========================

class TodoItem {
  final String id;
  final String title;
  final String category;
  final int priority; // 0: low, 1: medium, 2: high
  bool isDone;
  final DateTime createdAt;

  TodoItem({
    required this.id,
    required this.title,
    this.category = 'عام',
    this.priority = 1,
    this.isDone = false,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category,
        'priority': priority,
        'isDone': isDone,
        'createdAt': createdAt.toIso8601String(),
      };

  factory TodoItem.fromJson(Map<String, dynamic> json) => TodoItem(
        id: json['id'] as String,
        title: json['title'] as String,
        category: (json['category'] as String?) ?? 'عام',
        priority: (json['priority'] as int?) ?? 1,
        isDone: (json['isDone'] as bool?) ?? false,
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime.now(),
      );
}

class NoteItem {
  final String id;
  String title;
  String content;
  int colorIndex;
  DateTime updatedAt;

  NoteItem({
    required this.id,
    required this.title,
    required this.content,
    this.colorIndex = 0,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'content': content,
        'colorIndex': colorIndex,
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory NoteItem.fromJson(Map<String, dynamic> json) => NoteItem(
        id: json['id'] as String,
        title: json['title'] as String,
        content: json['content'] as String,
        colorIndex: (json['colorIndex'] as int?) ?? 0,
        updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ??
            DateTime.now(),
      );
}

class SoundClip {
  final String label;
  final String subtitle;
  final String assetPath;
  final String emoji;
  final Color color;

  const SoundClip({
    required this.label,
    required this.subtitle,
    required this.assetPath,
    required this.emoji,
    required this.color,
  });
}

const List<SoundClip> kCheerClips = [
  SoundClip(
    label: 'براااافوووووو!',
    subtitle: 'شاطر أوي يا بطل!',
    assetPath: 'sounds/bravo.mp3',
    emoji: '👏',
    color: Color(0xFF10B981),
  ),
  SoundClip(
    label: 'عااااااش!',
    subtitle: 'يا وحش كمل كده!',
    assetPath: 'sounds/aash.mp3',
    emoji: '🔥',
    color: Color(0xFFF59E0B),
  ),
  SoundClip(
    label: 'دبااااابه!',
    subtitle: 'مفيش حاجة توقفك!',
    assetPath: 'sounds/dababa.mp3',
    emoji: '💪',
    color: Color(0xFF8B5CF6),
  ),
  SoundClip(
    label: 'أسد يلا في إيه!',
    subtitle: 'جامد أوي!',
    assetPath: 'sounds/asad.mp3',
    emoji: '🦁',
    color: Color(0xFFEC4899),
  ),
];

const List<Color> kNoteColors = [
  Color(0xFF231B45),
  Color(0xFF15323A),
  Color(0xFF3A233A),
  Color(0xFF2C2F1E),
  Color(0xFF1E2942),
];

// =========================
// SPLASH SCREEN
// =========================

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnim;
  late final Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    _scaleAnim = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutBack,
    );
    _fadeAnim = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeIn,
    );
    _controller.forward();

    Timer(const Duration(milliseconds: 2400), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 550),
          pageBuilder: (_, _, _) => const MainShell(),
          transitionsBuilder: (_, animation, _, child) => FadeTransition(
            opacity: animation,
            child: child,
          ),
        ),
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [
              Color(0xFF1A103D),
              Color(0xFF0E0B1E),
              Color(0xFF071A19),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const Spacer(),
              ScaleTransition(
                scale: _scaleAnim,
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF8B5CF6).withValues(alpha: 0.45),
                        blurRadius: 36,
                        spreadRadius: 4,
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(30),
                    child: Image.asset(
                      'assets/icon/app_icon.png',
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 28),
              FadeTransition(
                opacity: _fadeAnim,
                child: Column(
                  children: [
                    Text(
                      'إنجاز',
                      style: GoogleFonts.cairo(
                        fontSize: 40,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'مهامك • مفكرتك • حماس مصري يومي',
                      style: GoogleFonts.cairo(
                        fontSize: 15,
                        color: Colors.white70,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              FadeTransition(
                opacity: _fadeAnim,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 24),
                  child: Column(
                    children: [
                      const SizedBox(
                        width: 28,
                        height: 28,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.6,
                          color: Color(0xFF10B981),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        '© 2026 $kCopyright',
                        style: GoogleFonts.cairo(
                          fontSize: 13,
                          color: Colors.white60,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =========================
// MAIN SHELL
// =========================

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;
  bool _soundEnabled = true;
  int _taskFilter = 0; // 0: all, 1: pending, 2: done
  String _searchQuery = '';
  List<TodoItem> _todos = [];
  List<NoteItem> _notes = [];

  final AudioPlayer _audioPlayer = AudioPlayer();
  late final ConfettiController _confettiController;
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(
      duration: const Duration(milliseconds: 1400),
    );
    _loadData();
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    final todosRaw = prefs.getString('todos_list');
    final notesRaw = prefs.getString('notes_list');
    final soundPref = prefs.getBool('sound_enabled') ?? true;

    List<TodoItem> loadedTodos = [];
    if (todosRaw != null && todosRaw.isNotEmpty) {
      final decoded = jsonDecode(todosRaw) as List<dynamic>;
      loadedTodos = decoded
          .map((e) => TodoItem.fromJson(e as Map<String, dynamic>))
          .toList();
    } else {
      loadedTodos = [
        TodoItem(
          id: '1',
          title: 'أول مهمة: جرب تعلم عليها صح واسمع التشجيع 🔥',
          category: 'ترحيب',
          priority: 2,
          createdAt: DateTime.now(),
        ),
        TodoItem(
          id: '2',
          title: 'اكتب فكرة جديدة في المفكرة',
          category: 'شخصي',
          priority: 1,
          createdAt: DateTime.now(),
        ),
        TodoItem(
          id: '3',
          title: 'ضيف الـ Widget على شاشة الموبايل',
          category: 'مهم',
          priority: 0,
          createdAt: DateTime.now(),
        ),
      ];
    }

    List<NoteItem> loadedNotes = [];
    if (notesRaw != null && notesRaw.isNotEmpty) {
      final decoded = jsonDecode(notesRaw) as List<dynamic>;
      loadedNotes = decoded
          .map((e) => NoteItem.fromJson(e as Map<String, dynamic>))
          .toList();
    } else {
      loadedNotes = [
        NoteItem(
          id: 'n1',
          title: 'أهلاً بيك في مفكرة إنجاز 📝',
          content:
              'هنا تقدر تكتب أفكارك، يومياتك، أو أي ملاحظات سريعة بكل سهولة وأمان.',
          colorIndex: 0,
          updatedAt: DateTime.now(),
        ),
      ];
    }

    setState(() {
      _todos = loadedTodos;
      _notes = loadedNotes;
      _soundEnabled = soundPref;
    });

    await _syncWidget();
  }

  Future<void> _saveData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'todos_list',
      jsonEncode(_todos.map((e) => e.toJson()).toList()),
    );
    await prefs.setString(
      'notes_list',
      jsonEncode(_notes.map((e) => e.toJson()).toList()),
    );
    await prefs.setBool('sound_enabled', _soundEnabled);
    await _syncWidget();
  }

  Future<void> _syncWidget() async {
    final total = _todos.length;
    final done = _todos.where((t) => t.isDone).length;
    final pendingList = _todos.where((t) => !t.isDone).toList();
    final nextTask = pendingList.isNotEmpty
        ? pendingList.first.title
        : (total > 0 ? 'خلصت كل مهامك! عاش يا بطل 🎉' : 'لا توجد مهام حالياً');
    final secondTask = pendingList.length > 1 ? pendingList[1].title : '';

    try {
      await HomeWidget.saveWidgetData<String>(
        'widget_title',
        'مهامي اليوم ($done/$total)',
      );
      await HomeWidget.saveWidgetData<String>('widget_task_1', nextTask);
      await HomeWidget.saveWidgetData<String>('widget_task_2', secondTask);
      await HomeWidget.saveWidgetData<int>('widget_done', done);
      await HomeWidget.saveWidgetData<int>('widget_total', total);
      await HomeWidget.updateWidget(
        androidName: kWidgetProviderName,
      );
    } catch (_) {
      // Widget update might be unavailable on non-Android environments
    }
  }

  Future<void> _playClip(SoundClip clip, {bool showBanner = true}) async {
    if (showBanner && mounted) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: clip.color,
          duration: const Duration(milliseconds: 2200),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          content: Row(
            children: [
              Text(clip.emoji, style: const TextStyle(fontSize: 24)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      clip.label,
                      style: GoogleFonts.cairo(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      clip.subtitle,
                      style: GoogleFonts.cairo(
                        fontSize: 12,
                        color: Colors.white.withValues(alpha: 0.92),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (!_soundEnabled) return;
    try {
      await _audioPlayer.stop();
      await _audioPlayer.play(AssetSource(clip.assetPath));
    } catch (_) {
      // Ignore playback errors on devices without audio output
    }
  }

  Future<void> _toggleTodo(TodoItem item) async {
    setState(() {
      item.isDone = !item.isDone;
    });
    await _saveData();

    if (item.isDone) {
      _confettiController.play();
      final clip = kCheerClips[_random.nextInt(kCheerClips.length)];
      await _playClip(clip);
    }
  }

  Future<void> _deleteTodo(TodoItem item) async {
    setState(() {
      _todos.removeWhere((t) => t.id == item.id);
    });
    await _saveData();
  }

  void _showAddTodoSheet() {
    final controller = TextEditingController();
    int selectedPriority = 1;
    String selectedCategory = 'عام';
    final categories = ['عام', 'شغل', 'دراسة', 'شخصي', 'رياضة'];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF17142C),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                20,
                20,
                MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 44,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'إضافة مهمة جديدة',
                    style: GoogleFonts.cairo(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: controller,
                    autofocus: true,
                    style: GoogleFonts.cairo(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'مثلاً: أخلص مذاكرة ساعتين...',
                      hintStyle: GoogleFonts.cairo(color: Colors.white38),
                      filled: true,
                      fillColor: const Color(0xFF0E0B1E),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'الأولوية',
                    style: GoogleFonts.cairo(
                      fontSize: 13,
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _priorityChip(
                        'عادي',
                        0,
                        selectedPriority,
                        const Color(0xFF10B981),
                        () => setModalState(() => selectedPriority = 0),
                      ),
                      const SizedBox(width: 8),
                      _priorityChip(
                        'متوسط',
                        1,
                        selectedPriority,
                        const Color(0xFFF59E0B),
                        () => setModalState(() => selectedPriority = 1),
                      ),
                      const SizedBox(width: 8),
                      _priorityChip(
                        'عاجل',
                        2,
                        selectedPriority,
                        const Color(0xFFEF4444),
                        () => setModalState(() => selectedPriority = 2),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'التصنيف',
                    style: GoogleFonts.cairo(
                      fontSize: 13,
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: categories.map((cat) {
                      final active = cat == selectedCategory;
                      return ChoiceChip(
                        label: Text(cat, style: GoogleFonts.cairo()),
                        selected: active,
                        selectedColor: const Color(0xFF8B5CF6),
                        backgroundColor: const Color(0xFF0E0B1E),
                        onSelected: (_) =>
                            setModalState(() => selectedCategory = cat),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF10B981),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: () {
                      final text = controller.text.trim();
                      if (text.isEmpty) return;
                      setState(() {
                        _todos.insert(
                          0,
                          TodoItem(
                            id: DateTime.now().microsecondsSinceEpoch
                                .toString(),
                            title: text,
                            category: selectedCategory,
                            priority: selectedPriority,
                            createdAt: DateTime.now(),
                          ),
                        );
                      });
                      _saveData();
                      Navigator.pop(ctx);
                    },
                    icon: const Icon(Icons.add_task_rounded),
                    label: Text(
                      'حفظ المهمة',
                      style: GoogleFonts.cairo(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _priorityChip(
    String label,
    int value,
    int selected,
    Color color,
    VoidCallback onTap,
  ) {
    final isSelected = value == selected;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected
                ? color.withValues(alpha: 0.22)
                : const Color(0xFF0E0B1E),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? color : Colors.white12,
              width: 1.4,
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: GoogleFonts.cairo(
                color: isSelected ? color : Colors.white70,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showNoteEditor({NoteItem? existing}) {
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final contentCtrl = TextEditingController(text: existing?.content ?? '');
    int colorIdx = existing?.colorIndex ?? 0;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF17142C),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                20,
                20,
                MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 44,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Text(
                        existing == null ? 'ملاحظة جديدة' : 'تعديل الملاحظة',
                        style: GoogleFonts.cairo(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      const Spacer(),
                      if (existing != null)
                        IconButton(
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            color: Color(0xFFEF4444),
                          ),
                          onPressed: () {
                            setState(() {
                              _notes.removeWhere((n) => n.id == existing.id);
                            });
                            _saveData();
                            Navigator.pop(ctx);
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: titleCtrl,
                    style: GoogleFonts.cairo(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                    decoration: InputDecoration(
                      hintText: 'عنوان الملاحظة...',
                      hintStyle: GoogleFonts.cairo(color: Colors.white38),
                      filled: true,
                      fillColor: kNoteColors[colorIdx],
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: contentCtrl,
                    maxLines: 5,
                    style: GoogleFonts.cairo(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'اكتب أفكارك أو يومياتك هنا...',
                      hintStyle: GoogleFonts.cairo(color: Colors.white38),
                      filled: true,
                      fillColor: kNoteColors[colorIdx],
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: List.generate(kNoteColors.length, (i) {
                      final active = i == colorIdx;
                      return GestureDetector(
                        onTap: () => setModalState(() => colorIdx = i),
                        child: Container(
                          margin: const EdgeInsets.only(left: 10),
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: kNoteColors[i],
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: active
                                  ? const Color(0xFF10B981)
                                  : Colors.white24,
                              width: active ? 2.5 : 1,
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 18),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF8B5CF6),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: () {
                      final title = titleCtrl.text.trim();
                      final content = contentCtrl.text.trim();
                      if (title.isEmpty && content.isEmpty) return;
                      setState(() {
                        if (existing == null) {
                          _notes.insert(
                            0,
                            NoteItem(
                              id: DateTime.now().microsecondsSinceEpoch
                                  .toString(),
                              title: title.isEmpty ? 'بدون عنوان' : title,
                              content: content,
                              colorIndex: colorIdx,
                              updatedAt: DateTime.now(),
                            ),
                          );
                        } else {
                          existing.title =
                              title.isEmpty ? 'بدون عنوان' : title;
                          existing.content = content;
                          existing.colorIndex = colorIdx;
                          existing.updatedAt = DateTime.now();
                        }
                      });
                      _saveData();
                      Navigator.pop(ctx);
                    },
                    icon: const Icon(Icons.save_rounded),
                    label: Text(
                      'حفظ في المفكرة',
                      style: GoogleFonts.cairo(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            title: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.asset(
                    'assets/icon/app_icon.png',
                    width: 34,
                    height: 34,
                  ),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _currentIndex == 0
                          ? 'إنجاز - مهامي'
                          : _currentIndex == 1
                              ? 'المفكرة'
                              : 'الأصوات والإعدادات',
                      style: GoogleFonts.cairo(
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                      ),
                    ),
                    Text(
                      '© $kCopyright',
                      style: GoogleFonts.cairo(
                        fontSize: 10.5,
                        color: Colors.white54,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            actions: [
              IconButton(
                tooltip: 'تفعيل/كتم الصوت',
                icon: Icon(
                  _soundEnabled
                      ? Icons.volume_up_rounded
                      : Icons.volume_off_rounded,
                  color: _soundEnabled
                      ? const Color(0xFF10B981)
                      : Colors.white38,
                ),
                onPressed: () {
                  setState(() => _soundEnabled = !_soundEnabled);
                  _saveData();
                },
              ),
            ],
          ),
          body: AnimatedSwitcher(
            duration: const Duration(milliseconds: 280),
            child: _currentIndex == 0
                ? _buildTodosTab()
                : _currentIndex == 1
                    ? _buildNotesTab()
                    : _buildSoundsAndSettingsTab(),
          ),
          floatingActionButton: _currentIndex == 2
              ? null
              : FloatingActionButton.extended(
                  onPressed: _currentIndex == 0
                      ? _showAddTodoSheet
                      : () => _showNoteEditor(),
                  backgroundColor: _currentIndex == 0
                      ? const Color(0xFF10B981)
                      : const Color(0xFF8B5CF6),
                  foregroundColor: Colors.white,
                  icon: Icon(
                    _currentIndex == 0
                        ? Icons.add_rounded
                        : Icons.note_add_rounded,
                  ),
                  label: Text(
                    _currentIndex == 0 ? 'مهمة جديدة' : 'ملاحظة جديدة',
                    style: GoogleFonts.cairo(fontWeight: FontWeight.w700),
                  ),
                ),
          bottomNavigationBar: NavigationBar(
            backgroundColor: const Color(0xFF120F24),
            indicatorColor: const Color(0xFF8B5CF6).withValues(alpha: 0.28),
            selectedIndex: _currentIndex,
            onDestinationSelected: (idx) => setState(() => _currentIndex = idx),
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.check_circle_outline_rounded),
                selectedIcon: Icon(
                  Icons.check_circle_rounded,
                  color: Color(0xFF10B981),
                ),
                label: 'المهام',
              ),
              NavigationDestination(
                icon: Icon(Icons.menu_book_outlined),
                selectedIcon: Icon(
                  Icons.menu_book_rounded,
                  color: Color(0xFF8B5CF6),
                ),
                label: 'المفكرة',
              ),
              NavigationDestination(
                icon: Icon(Icons.graphic_eq_rounded),
                selectedIcon: Icon(
                  Icons.graphic_eq_rounded,
                  color: Color(0xFFF59E0B),
                ),
                label: 'الحماس',
              ),
            ],
          ),
        ),
        Align(
          alignment: Alignment.topCenter,
          child: ConfettiWidget(
            confettiController: _confettiController,
            blastDirectionality: BlastDirectionality.explosive,
            shouldLoop: false,
            numberOfParticles: 24,
            gravity: 0.25,
            colors: const [
              Color(0xFF10B981),
              Color(0xFF8B5CF6),
              Color(0xFFF59E0B),
              Color(0xFFEC4899),
              Colors.white,
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTodosTab() {
    final total = _todos.length;
    final done = _todos.where((t) => t.isDone).length;
    final progress = total == 0 ? 0.0 : done / total;

    final filtered = _todos.where((t) {
      if (_taskFilter == 1) return !t.isDone;
      if (_taskFilter == 2) return t.isDone;
      return true;
    }).toList();

    return ListView(
      key: const ValueKey('todos_tab'),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      children: [
        // Hero Progress Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF2B1A63), Color(0xFF162C3B)],
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.08),
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF7C4DFF).withValues(alpha: 0.2),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      progress == 1 && total > 0
                          ? 'عاش يا بطل! خلصت كل حاجة 🎉'
                          : 'إنجازك النهارده',
                      style: GoogleFonts.cairo(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'أنجزت $done من أصل $total مهام',
                      style: GoogleFonts.cairo(
                        fontSize: 13.5,
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 8,
                        backgroundColor: Colors.white12,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          Color(0xFF10B981),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 18),
              Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 68,
                    height: 68,
                    child: CircularProgressIndicator(
                      value: progress,
                      strokeWidth: 7,
                      backgroundColor: Colors.white12,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        Color(0xFF10B981),
                      ),
                    ),
                  ),
                  Text(
                    '${(progress * 100).round()}%',
                    style: GoogleFonts.cairo(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // Filter Chips
        Row(
          children: [
            _filterButton('الكل ($total)', 0),
            const SizedBox(width: 8),
            _filterButton('متبقي (${total - done})', 1),
            const SizedBox(width: 8),
            _filterButton('مكتمل ($done)', 2),
          ],
        ),
        const SizedBox(height: 14),
        if (filtered.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 48),
            child: Column(
              children: [
                Icon(
                  Icons.task_alt_rounded,
                  size: 64,
                  color: Colors.white.withValues(alpha: 0.2),
                ),
                const SizedBox(height: 12),
                Text(
                  'مفيش مهام هنا حالياً',
                  style: GoogleFonts.cairo(
                    fontSize: 16,
                    color: Colors.white54,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          )
        else
          ...filtered.map((item) => _buildTodoCard(item)),
      ],
    );
  }

  Widget _filterButton(String label, int value) {
    final active = _taskFilter == value;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _taskFilter = value),
        borderRadius: BorderRadius.circular(14),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: active ? const Color(0xFF8B5CF6) : const Color(0xFF17142C),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: active ? const Color(0xFF8B5CF6) : Colors.white10,
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: GoogleFonts.cairo(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: active ? Colors.white : Colors.white70,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTodoCard(TodoItem item) {
    final priorityColor = item.priority == 2
        ? const Color(0xFFEF4444)
        : item.priority == 1
            ? const Color(0xFFF59E0B)
            : const Color(0xFF10B981);

    return Dismissible(
      key: ValueKey(item.id),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        alignment: Alignment.centerLeft,
        decoration: BoxDecoration(
          color: const Color(0xFFEF4444).withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Icon(Icons.delete_rounded, color: Colors.white),
      ),
      onDismissed: (_) => _deleteTodo(item),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: item.isDone
              ? const Color(0xFF112622)
              : const Color(0xFF17142C),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: item.isDone
                ? const Color(0xFF10B981).withValues(alpha: 0.45)
                : priorityColor.withValues(alpha: 0.35),
          ),
        ),
        child: ListTile(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          leading: InkWell(
            onTap: () => _toggleTodo(item),
            borderRadius: BorderRadius.circular(24),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: item.isDone
                    ? const Color(0xFF10B981)
                    : Colors.transparent,
                border: Border.all(
                  color: item.isDone ? const Color(0xFF10B981) : priorityColor,
                  width: 2.2,
                ),
              ),
              child: item.isDone
                  ? const Icon(Icons.check_rounded,
                      size: 18, color: Colors.white)
                  : null,
            ),
          ),
          title: Text(
            item.title,
            style: GoogleFonts.cairo(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: item.isDone ? Colors.white54 : Colors.white,
              decoration: item.isDone ? TextDecoration.lineThrough : null,
            ),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    item.category,
                    style: GoogleFonts.cairo(
                      fontSize: 11,
                      color: Colors.white70,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: priorityColor,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
          ),
          trailing: IconButton(
            icon: const Icon(
              Icons.delete_outline_rounded,
              color: Colors.white38,
              size: 20,
            ),
            onPressed: () => _deleteTodo(item),
          ),
          onTap: () => _toggleTodo(item),
        ),
      ),
    );
  }

  Widget _buildNotesTab() {
    final filteredNotes = _notes.where((n) {
      if (_searchQuery.trim().isEmpty) return true;
      final q = _searchQuery.toLowerCase();
      return n.title.toLowerCase().contains(q) ||
          n.content.toLowerCase().contains(q);
    }).toList();

    return ListView(
      key: const ValueKey('notes_tab'),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      children: [
        TextField(
          onChanged: (v) => setState(() => _searchQuery = v),
          style: GoogleFonts.cairo(color: Colors.white),
          decoration: InputDecoration(
            hintText: 'ابحث في مفكرتك...',
            hintStyle: GoogleFonts.cairo(color: Colors.white38),
            prefixIcon: const Icon(Icons.search_rounded, color: Colors.white54),
            filled: true,
            fillColor: const Color(0xFF17142C),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 14),
        if (filteredNotes.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 48),
            child: Column(
              children: [
                Icon(
                  Icons.menu_book_rounded,
                  size: 64,
                  color: Colors.white.withValues(alpha: 0.2),
                ),
                const SizedBox(height: 12),
                Text(
                  'مفيش ملاحظات لسه، ابدأ اكتب أول فكرة!',
                  style: GoogleFonts.cairo(
                    fontSize: 15,
                    color: Colors.white54,
                  ),
                ),
              ],
            ),
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.92,
            ),
            itemCount: filteredNotes.length,
            itemBuilder: (ctx, i) {
              final note = filteredNotes[i];
              return InkWell(
                onTap: () => _showNoteEditor(existing: note),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: kNoteColors[note.colorIndex % kNoteColors.length],
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.08),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        note.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.cairo(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: Text(
                          note.content,
                          maxLines: 5,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.cairo(
                            fontSize: 12.5,
                            color: Colors.white70,
                            height: 1.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${note.updatedAt.day}/${note.updatedAt.month}/${note.updatedAt.year}',
                        style: GoogleFonts.cairo(
                          fontSize: 10.5,
                          color: Colors.white38,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
      ],
    );
  }

  Widget _buildSoundsAndSettingsTab() {
    return ListView(
      key: const ValueKey('sounds_tab'),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: const Color(0xFF17142C),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Colors.white10),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'أصوات الحماس المصرية 🎤',
                style: GoogleFonts.cairo(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'اضغط على أي صوت علشان تجربه، والتطبيق هيشغل واحد عشوائي لما تخلص أي مهمة!',
                style: GoogleFonts.cairo(fontSize: 12.5, color: Colors.white60),
              ),
              const SizedBox(height: 14),
              ...kCheerClips.map(
                (clip) => Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: clip.color.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: clip.color.withValues(alpha: 0.4),
                    ),
                  ),
                  child: ListTile(
                    leading: Text(
                      clip.emoji,
                      style: const TextStyle(fontSize: 26),
                    ),
                    title: Text(
                      clip.label,
                      style: GoogleFonts.cairo(
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    subtitle: Text(
                      clip.subtitle,
                      style: GoogleFonts.cairo(
                        fontSize: 12,
                        color: Colors.white70,
                      ),
                    ),
                    trailing: IconButton(
                      icon: Icon(Icons.play_circle_fill_rounded,
                          color: clip.color, size: 34),
                      onPressed: () {
                        _confettiController.play();
                        _playClip(clip);
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: const Color(0xFF17142C),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Colors.white10),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'الـ Widget على شاشة الموبايل 📱',
                style: GoogleFonts.cairo(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'اضغط ضغطة طويلة على شاشة الموبايل الرئيسية ← اختر Widgets ← اختار "إنجاز" واسحبه للشاشة.',
                style: GoogleFonts.cairo(fontSize: 13, color: Colors.white70),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF8B5CF6),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () async {
                  await _syncWidget();
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'تم تحديث الـ Widget بنجاح ✅',
                        style: GoogleFonts.cairo(),
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.refresh_rounded),
                label: Text(
                  'تحديث الـ Widget الآن',
                  style: GoogleFonts.cairo(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Center(
          child: Column(
            children: [
              Text(
                'صُمّم وطُوّر بكل حب بواسطة',
                style: GoogleFonts.cairo(fontSize: 12, color: Colors.white54),
              ),
              const SizedBox(height: 4),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF8B5CF6), Color(0xFF10B981)],
                  ),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Text(
                  '© 2026 $kCopyright',
                  style: GoogleFonts.cairo(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
