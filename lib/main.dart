import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SportShefApp());
}

const _orange = Color(0xFFFF6B00);
const _surface = Color(0xFF202020);

class SportShefApp extends StatelessWidget {
  const SportShefApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SportShef',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF101010),
        colorScheme: ColorScheme.fromSeed(
          seedColor: _orange,
          primary: _orange,
          onPrimary: Colors.black,
          brightness: Brightness.dark,
        ),
        cardTheme: CardThemeData(
          color: _surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF101010),
          centerTitle: false,
        ),
      ),
      home: const SportShefHome(),
    );
  }
}

class WorkoutSet {
  WorkoutSet({required this.weight, required this.reps, this.completed = false});

  final double weight;
  final int reps;
  bool completed;
}

class SportShefHome extends StatefulWidget {
  const SportShefHome({super.key});

  @override
  State<SportShefHome> createState() => _SportShefHomeState();
}

class _SportShefHomeState extends State<SportShefHome> {
  int _tab = 0;
  void _startWorkout() {
    setState(() {
      _tab = 1;
    });
  }

  Widget _panel({required Widget child}) => Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: Padding(padding: const EdgeInsets.all(16), child: child),
      );

  Widget _header(String title, String caption) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 27)),
          const SizedBox(height: 5),
          Text(caption, style: const TextStyle(color: Colors.white54)),
          const SizedBox(height: 19),
        ],
      );

  Widget _macroProgress(String name, int current, int total, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(name, style: const TextStyle(fontSize: 12)),
            Text('$current / $total г',
                style: const TextStyle(fontSize: 12, color: Colors.white60)),
          ],
        ),
        const SizedBox(height: 5),
        LinearProgressIndicator(
          value: (current / total).clamp(0.0, 1.0),
          minHeight: 6,
          borderRadius: BorderRadius.circular(6),
          color: color,
          backgroundColor: Colors.white12,
        ),
        const SizedBox(height: 13),
      ],
    );
  }

  Widget _nutritionSummary() => _panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Питание сегодня',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
            const SizedBox(height: 18),
            Row(
              children: [
                SizedBox(
                  height: 105,
                  width: 105,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CircularProgressIndicator(
                        value: 1840 / 2500,
                        strokeWidth: 9,
                        strokeCap: StrokeCap.round,
                        color: _orange,
                        backgroundColor: Colors.white12,
                      ),
                      const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('1840',
                              style: TextStyle(
                                  fontSize: 23, fontWeight: FontWeight.bold)),
                          Text('из 2500 ккал',
                              style: TextStyle(
                                  fontSize: 10, color: Colors.white54)),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    children: [
                      _macroProgress('Белки', 142, 180, _orange),
                      _macroProgress(
                          'Жиры', 58, 80, const Color(0xFFF4C04D)),
                      _macroProgress(
                          'Углеводы', 187, 260, const Color(0xFF6FA8ED)),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      );

  Widget _waterCard() => const WaterDiary();

  Widget _dashboard() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _header('Время стать сильнее.', 'Каждый день — шаг к твоей цели.'),
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 15),
            padding: const EdgeInsets.all(19),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [_orange, Color(0xFFC94300)],
              ),
              borderRadius: BorderRadius.circular(19),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('ТРЕНИРОВКА СЕГОДНЯ',
                    style: TextStyle(fontSize: 11, letterSpacing: 1)),
                const SizedBox(height: 13),
                const Text('Личный дневник',
                    style: TextStyle(
                        fontSize: 25, fontWeight: FontWeight.w800)),
                const Text('Создай свою тренировку'),
                const SizedBox(height: 17),
                FilledButton(
                  onPressed: _startWorkout,
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Начать тренировку'),
                ),
              ],
            ),
          ),
          const NutritionDiary(summaryOnly: true),
          Row(
            children: [
              Expanded(
                child: _panel(
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Вес тела', style: TextStyle(color: Colors.white60)),
                      SizedBox(height: 8),
                      Text('82,4 кг',
                          style: TextStyle(
                              fontSize: 21, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: _panel(
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Тренировки',
                          style: TextStyle(color: Colors.white60)),
                      SizedBox(height: 8),
                      Text('12 / 16',
                          style: TextStyle(
                              color: _orange,
                              fontSize: 21,
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          _waterCard(),
        ],
      );

  Widget _workouts() => const WorkoutDiary();

  Widget _nutrition() => const NutritionDiary();

  Widget _progress() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _header('Мой прогресс', 'Демонстрационные показатели'),
          _panel(
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Вес тела'),
                SizedBox(height: 7),
                Text('82,4 кг',
                    style:
                        TextStyle(fontSize: 30, fontWeight: FontWeight.bold)),
                Text('−0,6 кг за неделю',
                    style: TextStyle(color: _orange)),
              ],
            ),
          ),
          _panel(
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Личные рекорды',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                SizedBox(height: 12),
                Text('Жим лёжа · 90 кг'),
                Divider(),
                Text('Приседания · 110 кг'),
                Divider(),
                Text('Становая тяга · 140 кг'),
              ],
            ),
          ),
        ],
      );

  final _musicSearch = TextEditingController();
  final _favorites = <String>{};
  String _musicQuery = '';
  String _selectedPlaylist = '';

  @override
  void dispose() {
    _musicSearch.dispose();
    super.dispose();
  }

  Widget _music() {
    const playlists = [
      ('Силовая тренировка', 'Энергичный ритм', Icons.fitness_center),
      ('Кардио и бег', 'Движение без остановки', Icons.directions_run),
      ('Разминка', 'Подготовка к тренировке', Icons.bolt),
      ('Восстановление', 'Спокойный ритм', Icons.spa),
    ];
    final visible = playlists.where((p) =>
        p.$1.toLowerCase().contains(_musicQuery.toLowerCase()));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _header('Музыка', 'Твой ритм. Твоя тренировка.'),
        TextField(
          controller: _musicSearch,
          onChanged: (value) => setState(() => _musicQuery = value),
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.search),
            hintText: 'Поиск подборок',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 16),
        _panel(child: const Text(
          'Музыкальный каталог пока не подключён. '
          'Воспроизведение недоступно до подключения лицензированного источника.',
        )),
        const Text('Подборки для тренировок',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        for (final p in visible)
          _panel(child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(p.$3, color: _orange, size: 32),
            title: Text(p.$1),
            subtitle: Text(p.$2),
            selected: _selectedPlaylist == p.$1,
            onTap: () => setState(() => _selectedPlaylist = p.$1),
            trailing: IconButton(
              tooltip: 'Избранное',
              icon: Icon(_favorites.contains(p.$1)
                  ? Icons.favorite : Icons.favorite_border, color: _orange),
              onPressed: () => setState(() {
                if (!_favorites.add(p.$1)) _favorites.remove(p.$1);
              }),
            ),
          )),
        if (visible.isEmpty) const Text('Подборки не найдены'),
        const SizedBox(height: 12),
        _panel(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Плеер · макет'),
            Text(_selectedPlaylist.isEmpty ? 'Выберите подборку' : _selectedPlaylist),
            const LinearProgressIndicator(value: 0),
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(onPressed: null, icon: Icon(Icons.skip_previous)),
                IconButton(onPressed: null, icon: Icon(Icons.play_circle, size: 40)),
                IconButton(onPressed: null, icon: Icon(Icons.skip_next)),
              ],
            ),
          ],
        )),
      ],
    );
  }

  Widget _profile() => const NutritionProfile();

  @override
  Widget build(BuildContext context) {
    final pages = [
      _dashboard(),
      _workouts(),
      _nutrition(),
      const SupplementDiary(),
      _progress(),
      _profile(),
      _music(),
    ];
    return Scaffold(
      appBar: AppBar(
        actions: [IconButton(tooltip: 'Спортивные добавки', icon: const Icon(Icons.medication_outlined), onPressed: () => setState(() => _tab = 3))],
        title: const Text.rich(
          TextSpan(
            children: [
              TextSpan(text: 'Sport', style: TextStyle(color: Colors.white)),
              TextSpan(text: 'Shef', style: TextStyle(color: _orange)),
            ],
          ),
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 25),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          children: [
            Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 760), child: pages[_tab])),
            const Padding(
              padding: EdgeInsets.all(14),
              child: Text(
                'Раздел прогресса пока содержит демонстрационные данные.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white38, fontSize: 11),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (index) => setState(() => _tab = index),
        backgroundColor: const Color(0xFF181818),
        indicatorColor: _orange.withValues(alpha: 0.18),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Главная'),
          NavigationDestination(
              icon: Icon(Icons.fitness_center), label: 'Тренировки'),
          NavigationDestination(
              icon: Icon(Icons.restaurant_outlined), label: 'Питание'),
          NavigationDestination(icon: Icon(Icons.medication_outlined), label: 'Добавки'),
          NavigationDestination(
              icon: Icon(Icons.show_chart_outlined), label: 'Прогресс'),
          NavigationDestination(
              icon: Icon(Icons.person_outline), label: 'Профиль'),
          NavigationDestination(icon: Icon(Icons.music_note), label: 'Музыка'),
        ],
      ),
    );
  }
}

class WorkoutDiary extends StatefulWidget {
  const WorkoutDiary({super.key});
  @override
  State<WorkoutDiary> createState() => _WorkoutDiaryState();
}

class _WorkoutDiaryState extends State<WorkoutDiary> {
  List<dynamic> sessions = [];
  int selected = 0;
  bool ready = false;
  String? error;
  @override
  void initState() {
    super.initState();
    load();
  }
  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final data = jsonDecode(prefs.getString('diary_v1') ?? '[]') as List;
      if (!mounted) return;
      setState(() { sessions = data; ready = true; error = null; });
    } catch (_) {
      if (mounted) setState(() => error = 'Ошибка загрузки дневника');
    }
  }
  Future<void> save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!await prefs.setString('diary_v1', jsonEncode(sessions))) {
        throw StateError('save');
      }
      if (mounted && error != null) setState(() => error = null);
    } catch (_) {
      if (mounted) setState(() => error = 'Ошибка сохранения. Повторите попытку.');
    }
  }
  void change(VoidCallback action) {
    setState(action);
    save();
  }
  Future<String?> ask(String title, {String initial = ''}) {
    String name = initial;
    return showDialog<String>(context: context, builder: (ctx) => AlertDialog(
      title: Text(title),
      content: TextFormField(initialValue: initial, autofocus: true, onChanged: (v) => name = v,
        decoration: const InputDecoration(labelText: 'Название')),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Отмена')),
        FilledButton(onPressed: () { if (name.trim().isNotEmpty) Navigator.pop(ctx, name.trim()); }, child: const Text('Добавить')),
      ],
    ));
  }
  Future<void> edit(dynamic entry) async {
    String weight = entry['weight'].toString();
    String reps = entry['reps'].toString();
    final form = GlobalKey<FormState>();
    final ok = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Подход'),
      content: Form(key: form, child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextFormField(initialValue: weight, onChanged: (v) => weight = v,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(labelText: 'Вес, кг'),
          validator: (v) { final n = double.tryParse((v ?? '').replaceAll(',', '.')); return n == null || !n.isFinite || n < 0 ? 'Введите вес от 0' : null; }),
        TextFormField(initialValue: reps, onChanged: (v) => reps = v,
          keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Повторения'),
          validator: (v) => (int.tryParse(v ?? '') ?? 0) < 1 ? 'Введите число больше 0' : null),
      ])),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Отмена')),
        FilledButton(onPressed: () { if (form.currentState!.validate()) Navigator.pop(ctx, true); }, child: const Text('Сохранить')),
      ],
    ));
    if (mounted && ok == true) change(() {
      entry['weight'] = double.parse(weight.replaceAll(',', '.'));
      entry['reps'] = int.parse(reps);
    });
  }
  Timer? restTimer;
  int remaining = 0;
  int restSeconds = 60;
  DateTime? deadline;
  void startRest() {
    restTimer?.cancel();
    deadline = DateTime.now().add(Duration(seconds: restSeconds));
    setState(() => remaining = restSeconds);
    restTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final seconds = deadline!.difference(DateTime.now()).inSeconds + 1;
      if (!mounted) { timer.cancel(); return; }
      setState(() => remaining = seconds > 0 ? seconds : 0);
      if (remaining == 0) timer.cancel();
    });
  }
  @override
  void dispose() {
    restTimer?.cancel();
    super.dispose();
  }
  Future<String?> chooseExercise({bool manage = false}) async {
    const catalog = <String, List<String>>{
      'Грудь': ['Жим штанги лёжа', 'Жим гантелей', 'Бабочка', 'Отжимания', 'Жим штанги на наклонной скамье', 'Жим гантелей на наклонной скамье', 'Жим штанги под отрицательным углом', 'Жим гантелей под отрицательным углом', 'Жим в Смите лёжа', 'Жим в Смите на наклонной', 'Жим в грудном тренажёре', 'Разведение гантелей лёжа', 'Разведение гантелей на наклонной', 'Кроссовер сверху вниз', 'Кроссовер снизу вверх', 'Кроссовер горизонтальный', 'Отжимания на брусьях с наклоном', 'Отжимания широким хватом', 'Отжимания с ногами на возвышении', 'Жим гантелей нейтральным хватом', 'Жим с резинкой', 'Пуловер с гантелью'],
      'Спина': ['Подтягивания', 'Тяга верхнего блока', 'Тяга гантели', 'Горизонтальная тяга', 'Подтягивания нейтральным хватом', 'Подтягивания обратным хватом', 'Подтягивания в гравитроне', 'Тяга штанги в наклоне', 'Тяга штанги обратным хватом', 'Тяга Т-грифа', 'Тяга Пендли', 'Тяга гантелей с упором грудью', 'Тяга верхнего блока узким хватом', 'Тяга верхнего блока одной рукой', 'Тяга нижнего блока одной рукой', 'Тяга прямыми руками на блоке', 'Пуловер в тренажёре', 'Австралийские подтягивания', 'Тяга резинки к поясу', 'Становая тяга', 'Гиперэкстензия', 'Тяга гири в наклоне'],
      'Ноги': ['Приседания', 'Жим ногами', 'Выпады', 'Сгибание ног', 'Подъём на носки', 'Фронтальные приседания', 'Гоблет-приседания', 'Приседания в Смите', 'Гакк-приседания', 'Приседания с поясом', 'Болгарские выпады', 'Выпады назад', 'Выпады в сторону', 'Ходьба выпадами', 'Разгибание ног в тренажёре', 'Жим ногами одной ногой', 'Зашагивания на платформу', 'Приседания на одной ноге', 'Сгибание ног сидя', 'Сгибание ног лёжа', 'Румынская тяга', 'Румынская тяга на одной ноге', 'Нордические сгибания', 'Сведение ног в тренажёре', 'Подъём на носки сидя', 'Подъём на носки в жиме ногами', 'Подъём носков на себя'],
      'Ягодицы': ['Ягодичный мост', 'Хип-траст со штангой', 'Хип-траст в Смите', 'Ягодичный мост одной ногой', 'Отведение ноги назад в кроссовере', 'Отведение ноги в сторону в кроссовере', 'Разведение ног в тренажёре', 'Махи ногой назад с резинкой', 'Боковые шаги с резинкой', 'Приседания сумо', 'Становая тяга сумо', 'Обратная гиперэкстензия', 'Лягушачий мост', 'Отведение бедра лёжа'],
      'Плечи': ['Жим гантелей сидя', 'Махи в стороны', 'Обратные разведения', 'Армейский жим', 'Жим штанги сидя', 'Жим Арнольда', 'Жим в тренажёре', 'Жим гири одной рукой', 'Жим в Смите сидя', 'Махи в стороны на блоке', 'Махи в стороны с резинкой', 'Подъём гантелей перед собой', 'Подъём диска перед собой', 'Обратная бабочка', 'Тяга каната к лицу', 'Разведение на заднюю дельту в кроссовере', 'Жим лэндмайн', 'Отжимания уголком'],
      'Бицепс': ['Подъём штанги на бицепс', 'Молотки', 'Подъём EZ-штанги', 'Подъём гантелей стоя', 'Подъём гантелей сидя', 'Подъём гантелей на наклонной скамье', 'Сгибание на скамье Скотта', 'Сгибание на блоке', 'Сгибание с канатом', 'Концентрированный подъём', 'Сгибание Зоттмана', 'Паучьи сгибания', 'Сгибание с резинкой', 'Сгибание в тренажёре'],
      'Трицепс': ['Разгибание рук на блоке', 'Французский жим', 'Жим узким хватом', 'Разгибание с канатом', 'Разгибание обратным хватом', 'Разгибание одной рукой на блоке', 'Разгибание над головой на блоке', 'Разгибание гантели над головой', 'Разгибание гантели в наклоне', 'Французский жим EZ-штанги', 'Отжимания на брусьях', 'Алмазные отжимания', 'Разгибание с резинкой', 'Разгибание в тренажёре'],
      'Пресс': ['Скручивания', 'Подъём ног', 'Обратные скручивания', 'Скручивания на блоке', 'Скручивания в тренажёре', 'Подъём коленей в висе', 'Подъём ног в висе', 'Подъём коленей в упоре', 'Велосипед', 'Русские повороты', 'Паллоф-пресс', 'Дровосек на блоке', 'Ролик для пресса', 'Мёртвый жук', 'Складка', 'Касания пяток'],
      'Трапеции и предплечья': ['Шраги со штангой', 'Шраги с гантелями', 'Шраги на блоке', 'Шраги с гирями', 'Сгибание кистей', 'Разгибание кистей', 'Обратное сгибание рук со штангой', 'Сгибание кистей с гантелью', 'Сжимание эспандера', 'Удержание дисков пальцами', 'Вращение предплечья с гантелью'],
      'Функциональные упражнения': ['Трастеры с гантелями', 'Махи гирей', 'Взятие гири на грудь', 'Турецкий подъём', 'Бёрпи', 'Запрыгивания на тумбу', 'Приседания с выпрыгиванием', 'Альпинист', 'Медвежья ходьба', 'Броски медицинбола', 'Толчок гантелей', 'Рывок гири'],
    };
    final prefs = await SharedPreferences.getInstance();
    final own = prefs.getStringList('custom_exercises_v1') ?? <String>[];
    if (!mounted) return null;
    String query = '', newName = '';
    String normalize(String v) => v.toLowerCase().replaceAll('ё', 'е').trim();
    bool matches(String v) => normalize(query).split(RegExp(r'\s+')).every((w) => normalize(v).contains(w));
    return showDialog<String>(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx, refresh) => AlertDialog(
      title: Text(manage ? 'Мои упражнения' : 'Каталог упражнений'),
      content: SizedBox(width: 440, child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(decoration: const InputDecoration(labelText: 'Поиск упражнения', prefixIcon: Icon(Icons.search)), onChanged: (v) => refresh(() => query = v)),
        ExpansionTile(initiallyExpanded: true, title: Text('Мои упражнения (${own.length})'), children: [
          TextField(decoration: const InputDecoration(labelText: 'Название своего упражнения'), onChanged: (v) => newName = v),
          FilledButton(onPressed: () async {
            final name = newName.trim();
            if (name.isEmpty || own.any((v) => normalize(v) == normalize(name))) return;
            final next = [...own, name];
            if (await prefs.setStringList('custom_exercises_v1', next) && ctx.mounted) refresh(() { own.add(name); });
          }, child: const Text('Сохранить своё упражнение')),
          for (final name in own.where(matches)) ListTile(title: Text(name), onTap: manage ? null : () => Navigator.pop(ctx, name), trailing: IconButton(icon: const Icon(Icons.delete_outline), tooltip: 'Удалить из каталога', onPressed: () async {
            final next = own.where((v) => v != name).toList();
            if (await prefs.setStringList('custom_exercises_v1', next) && ctx.mounted) refresh(() => own.remove(name));
          })),
        ]),
        if (!manage) for (final group in catalog.entries)
          if (group.value.any(matches)) ExpansionTile(key: ValueKey(group.key + (query.isEmpty ? 'all' : 'search')), initiallyExpanded: query.isNotEmpty, title: Text('${group.key} (${group.value.where(matches).length})'), children: [
            for (final name in group.value.where(matches)) ListTile(title: Text(name), onTap: () => Navigator.pop(ctx, name)),
          ]),
      ]))),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Закрыть'))],
    )));
  }
  Future<void> weeklyPlan() async {
    const days = ['Понедельник','Вторник','Среда','Четверг','Пятница','Суббота','Воскресенье'];
    final now = DateTime.now();
    final monday = DateTime(now.year, now.month, now.day).subtract(Duration(days: now.weekday - 1));
    final choices = <int, int>{};
    final ok = await showDialog<bool>(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx, refresh) => AlertDialog(
      title: const Text('Программа на неделю'),
      content: SizedBox(width: 440, child: SingleChildScrollView(child: Column(children: [
        const Text('Выберите тренировку из дневника для каждого дня текущей недели.'),
        for (int d = 0; d < 7; d++) ...[
          const SizedBox(height: 12),
          Align(alignment: Alignment.centerLeft, child: Text(days[d])),
          DropdownButton<int>(isExpanded: true, value: choices[d] ?? -1, items: [
            const DropdownMenuItem(value: -1, child: Text('Отдых')),
            for (int i = 0; i < sessions.length; i++) DropdownMenuItem(value: i, child: Text(sessions[i]['name'] as String, overflow: TextOverflow.ellipsis)),
          ], onChanged: (v) => refresh(() => choices[d] = v ?? -1)),
        ],
      ]))),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Отмена')),
        FilledButton(onPressed: choices.values.any((v) => v >= 0) ? () => Navigator.pop(ctx, true) : null, child: const Text('Добавить в дневник')),
      ],
    )));
    if (!mounted || ok != true) return;
    final copies = <dynamic>[];
    for (final entry in choices.entries) {
      if (entry.value < 0) continue;
      final copy = jsonDecode(jsonEncode(sessions[entry.value])) as Map<String, dynamic>;
      copy['date'] = monday.add(Duration(days: entry.key)).toIso8601String();
      copy['finished'] = false;
      for (final e in copy['exercises'] as List) {
        for (final set in e['sets'] as List) { set['done'] = false; }
      }
      copies.add(copy);
    }
    change(() { sessions.addAll(copies); selected = sessions.length - 1; });
  }

  Future<void> calendar() async {
    final now = DateTime.now();
    final picked = await showDatePicker(context: context, initialDate: now,
      firstDate: DateTime(2000), lastDate: DateTime(2100));
    if (!mounted || picked == null) return;
    final matches = <int>[for (int i = 0; i < sessions.length; i++)
      if (DateUtils.isSameDay(DateTime.tryParse(sessions[i]['date'].toString()), picked)) i];
    final choice = await showDialog<int>(context: context, builder: (ctx) => AlertDialog(
      title: Text('${picked.day}.${picked.month}.${picked.year}'),
      content: SizedBox(width: 400, child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
        if (matches.isEmpty) const Text('На этот день нет тренировок'),
        for (final i in matches) ListTile(title: Text(sessions[i]['name'] as String),
          subtitle: Text(sessions[i]['finished'] == true ? 'Завершена' : 'Не завершена'),
          onTap: () => Navigator.pop(ctx, i)),
      ]))),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Закрыть')),
        FilledButton(onPressed: () => Navigator.pop(ctx, -1), child: const Text('Новая тренировка'))],
    ));
    if (!mounted || choice == null) return;
    if (choice >= 0) { setState(() => selected = choice); return; }
    final name = await ask('Новая тренировка');
    if (!mounted || name == null) return;
    change(() { sessions.add({'name': name, 'date': picked.toIso8601String(), 'finished': false, 'exercises': <dynamic>[]}); selected = sessions.length - 1; });
  }

  Widget statistics() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final records = <String, double>{};
    final finished = sessions.where((s) => s['finished'] == true).toList();
    for (final session in finished) {
      for (final e in session['exercises'] as List) {
        final name = e['name'].toString().trim().toLowerCase();
        for (final set in e['sets'] as List) {
          if (set['done'] != true) continue;
          final weight = (set['weight'] as num).toDouble();
          if (weight > (records[name] ?? -1)) records[name] = weight;
        }
      }
    }
    int count(DateTime from) => finished.where((s) {
      final date = DateTime.parse(s['date'] as String);
      return !date.isBefore(from) && date.isBefore(today.add(const Duration(days: 1)));
    }).length;
    return Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Статистика', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      Text('Неделя: ${count(today.subtract(Duration(days: today.weekday - 1)))} · Месяц: ${count(DateTime(now.year, now.month))} · Год: ${count(DateTime(now.year))}'),
      const SizedBox(height: 8),
      const Text('Личные рекорды · максимальный вес подхода'),
      if (records.isEmpty) const Text('Пока нет завершённых подходов'),
      for (final e in records.entries) Text('${e.key}: ${e.value} кг'),
    ])));
  }

  Future<void> pickDate(dynamic session) async {
    final date = DateTime.parse(session['date'] as String);
    final picked = await showDatePicker(context: context, initialDate: date,
      firstDate: DateTime(2000), lastDate: DateTime(2100));
    if (mounted && picked != null) change(() => session['date'] = picked.toIso8601String());
  }
  void repeatSession(dynamic session) {
    final copy = jsonDecode(jsonEncode(session)) as Map<String, dynamic>;
    copy['date'] = DateTime.now().toIso8601String();
    copy['finished'] = false;
    for (final e in copy['exercises'] as List) {
      for (final set in e['sets'] as List) { set['done'] = false; }
    }
    restTimer?.cancel();
    change(() { remaining = 0; sessions.add(copy); selected = sessions.length - 1; });
  }
  Future<void> removeSession(dynamic session) async {
    final yes = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Удалить тренировку?'),
      content: Text('Запись «${session['name']}» будет удалена.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Отмена')),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Удалить')),
      ],
    ));
    if (!mounted || yes != true) return;
    restTimer?.cancel();
    change(() { remaining = 0; sessions.remove(session); selected = 0; });
  }
  Map<String, dynamic> previousSet(String name) {
    for (final session in sessions.reversed) {
      if (session['finished'] != true) continue;
      for (final e in session['exercises'] as List) {
        if (e['name'].toString().trim().toLowerCase() != name.trim().toLowerCase()) continue;
        for (final set in (e['sets'] as List).reversed) {
          if (set['done'] == true) return {'weight': set['weight'], 'reps': set['reps'], 'done': false};
        }
      }
    }
    return newSet();
  }
  Map<String, dynamic> newSet() => {'weight': 0.0, 'reps': 10, 'done': false};
  @override
  Widget build(BuildContext context) {
    final session = sessions.isEmpty ? null : sessions[selected];
    final exercises = session == null ? <dynamic>[] : session['exercises'] as List;
    final finished = session != null && session['finished'] == true;
    final completed = exercises.expand((e) => e['sets'] as List).where((s) => s['done'] == true).toList();
    final totalWeight = completed.fold<double>(0, (sum, s) => sum + (s['weight'] as num).toDouble());
    final totalReps = completed.fold<int>(0, (sum, s) => sum + (s['reps'] as num).toInt());
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      OutlinedButton.icon(onPressed: () => chooseExercise(manage: true), icon: const Icon(Icons.fitness_center), label: const Text('Мои упражнения')),
      const Text('Тренировки', style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold)),
      const Text('Личный дневник'),
      if (error != null) Text(error!, style: const TextStyle(color: Colors.redAccent)),
      if (error != null) TextButton(onPressed: ready ? save : load, child: const Text('Повторить')),
      if (!ready && error == null) const CircularProgressIndicator(),
      if (ready) FilledButton.icon(icon: const Icon(Icons.add), label: const Text('Новая тренировка'), onPressed: () async {
        final name = await ask('Новая тренировка');
        if (!mounted || name == null) return;
        change(() {
          sessions.add({'name': name, 'date': DateTime.now().toIso8601String(), 'finished': false, 'exercises': <dynamic>[]});
          selected = sessions.length - 1;
        });
      }),
      if (ready) Wrap(spacing: 8, children: [
        OutlinedButton.icon(onPressed: calendar, icon: const Icon(Icons.calendar_month), label: const Text('Календарь')),
        OutlinedButton.icon(onPressed: sessions.isEmpty ? null : weeklyPlan, icon: const Icon(Icons.view_week), label: const Text('План недели')),
      ]),
      if (ready) statistics(),
      if (session != null) ...[
        DropdownButton<int>(isExpanded: true, value: selected, items: [
          for (int i = 0; i < sessions.length; i++)
            DropdownMenuItem(value: i, child: Text("${sessions[i]['name']} · ${sessions[i]['date'].toString().substring(0, 10)}", overflow: TextOverflow.ellipsis)),
        ], onChanged: (v) { if (v != null) setState(() => selected = v); }),
        Wrap(spacing: 8, runSpacing: 4, children: [
          TextButton.icon(onPressed: () => pickDate(session), icon: const Icon(Icons.calendar_today), label: const Text('Дата')),
          TextButton.icon(onPressed: () => repeatSession(session), icon: const Icon(Icons.copy), label: const Text('Повторить')),
          TextButton.icon(onPressed: () async {
            final name = await ask('Переименовать тренировку', initial: session['name'] as String);
            if (mounted && name != null) change(() => session['name'] = name);
          }, icon: const Icon(Icons.edit), label: const Text('Название')),
          TextButton.icon(onPressed: () => removeSession(session), icon: const Icon(Icons.delete_outline), label: const Text('Удалить')),
        ]),
        Text(finished ? 'Тренировка завершена' : 'Тренировка в процессе'),
        Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Общий вес: ${totalWeight.toStringAsFixed(totalWeight % 1 == 0 ? 0 : 2)} кг', style: const TextStyle(color: _orange, fontSize: 22, fontWeight: FontWeight.bold)),
          Text('${completed.length} подходов · $totalReps повторений'),
          const Text('Сумма веса выполненных подходов', style: TextStyle(color: Colors.white60)),
        ]))),
        if (!finished) Card(child: Padding(padding: const EdgeInsets.all(12), child: Wrap(spacing: 12, crossAxisAlignment: WrapCrossAlignment.center, children: [
          const Icon(Icons.timer_outlined),
          Text('Отдых: ${remaining ~/ 60}:${(remaining % 60).toString().padLeft(2, '0')}'),
          DropdownButton<int>(value: restSeconds, items: [for (final n in [30, 60, 90, 120]) DropdownMenuItem(value: n, child: Text('$n сек'))], onChanged: (v) { if (v != null) setState(() => restSeconds = v); }),
          TextButton(onPressed: startRest, child: const Text('Старт')),
          TextButton(onPressed: () { restTimer?.cancel(); setState(() => remaining = 0); }, child: const Text('Стоп')),
        ]))),
        for (final exercise in exercises)
          Card(child: Padding(padding: const EdgeInsets.all(12), child: Column(children: [
            Row(children: [
              Expanded(child: Text(exercise['name'] as String, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
              if (!finished) IconButton(icon: const Icon(Icons.delete_outline), onPressed: () => change(() => exercises.remove(exercise))),
            ]),
            for (final item in (exercise['sets'] as List).asMap().entries)
              Row(children: [
                Text('${item.key + 1}'),
                Expanded(child: TextButton(onPressed: finished ? null : () => edit(item.value), child: Text("${item.value['weight']} кг × ${item.value['reps']}"))),
                Checkbox(value: item.value['done'] == true, onChanged: finished ? null : (v) { change(() => item.value['done'] = v ?? false); if (v == true) startRest(); }),
                if (!finished) IconButton(icon: const Icon(Icons.close), onPressed: () => change(() => (exercise['sets'] as List).removeAt(item.key))),
              ]),
            if (!finished) TextButton.icon(onPressed: () => change(() => (exercise['sets'] as List).add(newSet())), icon: const Icon(Icons.add), label: const Text('Подход')),
          ]))),
        if (!finished) ...[
          OutlinedButton.icon(icon: const Icon(Icons.add), label: const Text('Добавить упражнение'), onPressed: () async {
            final name = await chooseExercise();
            if (!mounted || name == null) return;
            change(() => exercises.add({'name': name, 'sets': [previousSet(name)]}));
          }),
          FilledButton(onPressed: exercises.any((e) => (e['sets'] as List).any((s) => s['done'] == true)) ? () => change(() => session['finished'] = true) : null, child: const Text('Завершить тренировку')),
        ] else TextButton(onPressed: () => change(() => session['finished'] = false), child: const Text('Редактировать')),
      ],
    ]);
  }
}

class NutritionDiary extends StatefulWidget {
  const NutritionDiary({super.key, this.summaryOnly = false});
  final bool summaryOnly;
  @override
  State<NutritionDiary> createState() => _NutritionDiaryState();
}

class _NutritionDiaryState extends State<NutritionDiary> {
  List<dynamic> entries = [];
  List<dynamic> recipes = [];
  List<dynamic> supplements = [];
  List<dynamic> goals = [2500, 180, 80, 260];
  DateTime day = DateTime.now();
  bool ready = false;
  String? error;
  static const labels = ['Калории, ккал', 'Белки, г', 'Жиры, г', 'Углеводы, г'];
  static const foods = <List<dynamic>>[
    ['Куриная грудка сырая', 120, 22.5, 2.6, 0],
    ['Куриная грудка готовая', 165, 31, 3.6, 0],
    ['Индейка грудка сырая', 114, 23.7, 1.5, 0],
    ['Говядина постная сырая', 137, 21, 5, 0],
    ['Свинина вырезка сырая', 120, 22, 3, 0],
    ['Лосось сырой', 208, 20, 13, 0],
    ['Треска сырая', 82, 18, 0.7, 0],
    ['Тунец в собственном соку', 116, 26, 1, 0],
    ['Креветки варёные', 99, 24, 0.3, 0.2],
    ['Яйцо варёное', 155, 12.6, 10.6, 1.1],
    ['Яичный белок', 52, 10.9, 0.2, 0.7],
    ['Молоко 2.5%', 52, 3, 2.5, 4.7],
    ['Кефир 1%', 40, 3, 1, 4],
    ['Творог 5%', 121, 17, 5, 1.8],
    ['Творог обезжиренный', 80, 16, 0.5, 3],
    ['Йогурт натуральный', 61, 3.5, 3.3, 4.7],
    ['Сметана 20%', 206, 2.5, 20, 3.4],
    ['Сыр чеддер', 403, 25, 33, 1.3],
    ['Масло сливочное', 717, 0.9, 81, 0.1],
    ['Рис сухой', 365, 7.1, 0.7, 80],
    ['Рис варёный', 130, 2.7, 0.3, 28.2],
    ['Гречка сухая', 343, 13.3, 3.4, 71.5],
    ['Гречка варёная', 92, 3.4, 0.6, 19.9],
    ['Овсяные хлопья сухие', 379, 13.2, 6.5, 67.7],
    ['Макароны сухие', 371, 13, 1.5, 75],
    ['Макароны варёные', 158, 5.8, 0.9, 30.9],
    ['Чечевица варёная', 116, 9, 0.4, 20],
    ['Нут варёный', 164, 8.9, 2.6, 27.4],
    ['Фасоль варёная', 127, 8.7, 0.5, 22.8],
    ['Картофель варёный', 87, 1.9, 0.1, 20.1],
    ['Картофель сырой', 77, 2, 0.1, 17],
    ['Морковь', 41, 0.9, 0.2, 9.6],
    ['Огурец', 15, 0.7, 0.1, 3.6],
    ['Помидор', 18, 0.9, 0.2, 3.9],
    ['Капуста белокочанная', 25, 1.3, 0.1, 5.8],
    ['Брокколи', 34, 2.8, 0.4, 6.6],
    ['Цветная капуста', 25, 1.9, 0.3, 5],
    ['Перец сладкий', 31, 1, 0.3, 6],
    ['Лук репчатый', 40, 1.1, 0.1, 9.3],
    ['Шпинат', 23, 2.9, 0.4, 3.6],
    ['Кабачок', 17, 1.2, 0.3, 3.1],
    ['Свёкла', 43, 1.6, 0.2, 9.6],
    ['Яблоко', 52, 0.3, 0.2, 13.8],
    ['Банан', 89, 1.1, 0.3, 22.8],
    ['Апельсин', 47, 0.9, 0.1, 11.8],
    ['Груша', 57, 0.4, 0.1, 15.2],
    ['Виноград', 69, 0.7, 0.2, 18.1],
    ['Клубника', 32, 0.7, 0.3, 7.7],
    ['Черника', 57, 0.7, 0.3, 14.5],
    ['Малина', 52, 1.2, 0.7, 11.9],
    ['Авокадо', 160, 2, 14.7, 8.5],
    ['Киви', 61, 1.1, 0.5, 14.7],
    ['Арбуз', 30, 0.6, 0.2, 7.6],
    ['Хлеб белый', 265, 9, 3.2, 49],
    ['Хлеб ржаной', 259, 8.5, 3.3, 48],
    ['Миндаль', 579, 21, 50, 22],
    ['Грецкий орех', 654, 15, 65, 14],
    ['Арахис', 567, 26, 49, 16],
    ['Кешью', 553, 18, 44, 30],
    ['Семечки подсолнечника', 584, 21, 51, 20],
    ['Оливковое масло', 884, 0, 100, 0],
    ['Подсолнечное масло', 884, 0, 100, 0],
    ['Мёд', 304, 0.3, 0, 82.4],
    ['Сахар', 387, 0, 0, 100],
    ['Шоколад тёмный', 598, 7.8, 42.6, 45.9],
    ['Кофе без сахара', 1, 0.1, 0, 0],
    ['Чай без сахара', 1, 0, 0, 0],
    ['Вода', 0, 0, 0, 0],
    ['Апельсиновый сок', 45, 0.7, 0.2, 10.4],
    ['Шампиньоны', 22, 3.1, 0.3, 3.3],
    ['Куриное бедро без кожи сырое', 121, 19.7, 4.1, 0],
    ['Куриная голень сырая', 120, 19, 4.2, 0],
    ['Куриная печень сырая', 119, 16.9, 4.8, 0.7],
    ['Утиная грудка без кожи сырая', 123, 20, 4.3, 0],
    ['Говяжья печень сырая', 135, 20.4, 3.6, 3.9],
    ['Баранина постная сырая', 143, 20, 6.5, 0],
    ['Кролик сырой', 136, 20, 5.6, 0],
    ['Скумбрия сырая', 205, 18.6, 13.9, 0],
    ['Сельдь сырая', 158, 18, 9, 0],
    ['Минтай сырой', 92, 19.4, 1, 0],
    ['Горбуша сырая', 127, 20.5, 4.4, 0],
    ['Форель сырая', 148, 20.5, 6.5, 0],
    ['Щука сырая', 88, 19.3, 0.7, 0],
    ['Кальмар сырой', 92, 15.6, 1.4, 3.1],
    ['Мидии сырые', 86, 11.9, 2.2, 3.7],
    ['Устрицы сырые', 68, 7, 2.5, 3.9],
    ['Яйцо сырое', 143, 12.6, 9.5, 0.7],
    ['Яичный желток', 322, 15.9, 26.5, 3.6],
    ['Молоко обезжиренное', 34, 3.4, 0.1, 5],
    ['Молоко 3.2%', 60, 3, 3.2, 4.7],
    ['Кефир 2.5%', 53, 3, 2.5, 4],
    ['Ряженка 4%', 67, 2.8, 4, 4.2],
    ['Сливки 10%', 118, 3, 10, 4],
    ['Сливки 20%', 206, 2.8, 20, 3.7],
    ['Сметана 10%', 119, 3, 10, 3.9],
    ['Творог 9%', 159, 16.7, 9, 2],
    ['Моцарелла', 280, 28, 17, 3],
    ['Пармезан', 431, 38, 29, 4],
    ['Фета', 264, 14.2, 21.3, 4.1],
    ['Рикотта', 174, 11.3, 13, 3],
    ['Йогурт греческий без жира', 59, 10, 0.4, 3.6],
    ['Перловка сухая', 352, 9.9, 1.2, 77.7],
    ['Перловка варёная', 123, 2.3, 0.4, 28.2],
    ['Пшено сухое', 378, 11, 4.2, 73],
    ['Пшено варёное', 119, 3.5, 1, 23.7],
    ['Булгур сухой', 342, 12.3, 1.3, 75.9],
    ['Булгур варёный', 83, 3.1, 0.2, 18.6],
    ['Киноа сухая', 368, 14.1, 6.1, 64.2],
    ['Киноа варёная', 120, 4.4, 1.9, 21.3],
    ['Кускус сухой', 376, 12.8, 0.6, 77.4],
    ['Кускус варёный', 112, 3.8, 0.2, 23.2],
    ['Рис бурый варёный', 123, 2.7, 1, 25.6],
    ['Манная крупа сухая', 360, 12.7, 1.1, 72.8],
    ['Мука пшеничная', 364, 10.3, 1, 76.3],
    ['Мука ржаная', 325, 10.9, 1.5, 75.9],
    ['Горох варёный', 118, 8.3, 0.4, 21.1],
    ['Соя варёная', 172, 18.2, 9, 8.4],
    ['Тофу плотный', 144, 17.3, 8.7, 2.8],
    ['Эдамаме варёные', 121, 11.9, 5.2, 8.9],
    ['Батат сырой', 86, 1.6, 0.1, 20.1],
    ['Тыква', 26, 1, 0.1, 6.5],
    ['Баклажан', 25, 1, 0.2, 5.9],
    ['Редис', 16, 0.7, 0.1, 3.4],
    ['Репа', 28, 0.9, 0.1, 6.4],
    ['Сельдерей стебель', 14, 0.7, 0.2, 3],
    ['Спаржа', 20, 2.2, 0.1, 3.9],
    ['Капуста краснокочанная', 31, 1.4, 0.2, 7.4],
    ['Капуста брюссельская', 43, 3.4, 0.3, 9],
    ['Капуста пекинская', 16, 1.2, 0.2, 3.2],
    ['Салат айсберг', 14, 0.9, 0.1, 3],
    ['Руккола', 25, 2.6, 0.7, 3.7],
    ['Петрушка', 36, 3, 0.8, 6.3],
    ['Укроп', 43, 3.5, 1.1, 7],
    ['Чеснок', 149, 6.4, 0.5, 33],
    ['Имбирь', 80, 1.8, 0.8, 17.8],
    ['Кукуруза варёная', 96, 3.4, 1.5, 21],
    ['Горошек зелёный', 81, 5.4, 0.4, 14.5],
    ['Вешенки', 33, 3.3, 0.4, 6.1],
    ['Шиитаке', 34, 2.2, 0.5, 6.8],
    ['Персик', 39, 0.9, 0.3, 9.5],
    ['Нектарин', 44, 1.1, 0.3, 10.6],
    ['Абрикос', 48, 1.4, 0.4, 11.1],
    ['Слива', 46, 0.7, 0.3, 11.4],
    ['Вишня', 50, 1, 0.3, 12.2],
    ['Черешня', 63, 1.1, 0.2, 16],
    ['Манго', 60, 0.8, 0.4, 15],
    ['Ананас', 50, 0.5, 0.1, 13.1],
    ['Папайя', 43, 0.5, 0.3, 10.8],
    ['Грейпфрут', 42, 0.8, 0.1, 10.7],
    ['Мандарин', 53, 0.8, 0.3, 13.3],
    ['Лимон', 29, 1.1, 0.3, 9.3],
    ['Гранат', 83, 1.7, 1.2, 18.7],
    ['Хурма', 70, 0.6, 0.2, 18.6],
    ['Дыня', 34, 0.8, 0.2, 8.2],
    ['Ежевика', 43, 1.4, 0.5, 9.6],
    ['Клюква', 46, 0.4, 0.1, 12.2],
    ['Смородина чёрная', 63, 1.4, 0.4, 15.4],
    ['Изюм', 299, 3.1, 0.5, 79],
    ['Курага', 241, 3.4, 0.5, 63],
    ['Чернослив', 240, 2.2, 0.4, 64],
    ['Финики сушёные', 282, 2.5, 0.4, 75],
    ['Фундук', 628, 15, 61, 17],
    ['Фисташки', 560, 20, 45, 27],
    ['Бразильский орех', 659, 14, 67, 12],
    ['Кедровый орех', 673, 14, 68, 13],
    ['Семена тыквы', 559, 30, 49, 11],
    ['Семена льна', 534, 18, 42, 29],
    ['Семена чиа', 486, 16.5, 30.7, 42.1],
    ['Кунжут', 573, 17.7, 49.7, 23.4],
    ['Арахисовая паста без сахара', 588, 25, 50, 20],
    ['Кокосовая мякоть', 354, 3.3, 33.5, 15.2],
    ['Масло кокосовое', 892, 0, 99, 0],
    ['Масло рапсовое', 884, 0, 100, 0],
    ['Хлеб цельнозерновой', 247, 13, 3.4, 41],
    ['Лаваш пшеничный', 275, 9, 1.2, 56],
    ['Багет', 274, 9, 2, 56],
    ['Какао порошок без сахара', 228, 19.6, 13.7, 57.9],
    ['Кленовый сироп', 260, 0, 0, 67],
    ['Яблочный сок', 46, 0.1, 0.1, 11.3],
    ['Томатный сок', 17, 0.8, 0.3, 3.5],
    ['Кокосовая вода', 19, 0.7, 0.2, 3.7],
    ['butter,with salt', 717, 0.85, 81.11, 0.06, 'г', 'USDA 1001'],
    ['milk,choc,fluid,comm,whl,w/ added vit a & vitamin d', 83, 3.17, 3.39, 10.34, 'г', 'USDA 1102'],
    ['reddi wip fat free whipped topping', 149, 3, 5, 25, 'г', 'USDA 1200'],
    ['allspice,ground', 263, 6.09, 8.69, 72.12, 'г', 'USDA 2001'],
    ['gerber graduates fruit strips real fruit bars', 330, 0.82, 2.24, 76.61, 'г', 'USDA 3019'],
    ['zwieback', 426, 10.1, 9.7, 74.2, 'г', 'USDA 3217'],
    ['child formula,mead johnson,portagen,w/ iron,pdr,not recon', 483, 16.5, 22, 54.8, 'г', 'USDA 3819'],
    ['toddler formula, mead johnson, enfagrow premium, rtf', 64, 1.78, 3.63, 7.18, 'г', 'USDA 3968'],
    ['fat,beef tallow', 902, 0, 100, 0, 'г', 'USDA 4001'],
    ['salad drsng,italian drsng,comm,reg', 291, 0.38, 28.37, 10.43, 'г', 'USDA 4114'],
    ['salad drsng,french drsng,fat-free', 132, 0.2, 0.27, 32.14, 'г', 'USDA 4367'],
    ['oil,cocoa butter', 884, 0, 100, 0, 'г', 'USDA 4501'],
    ['margarine-like,veg oil-butter sprd,tub,w/ salt', 362, 1, 40, 1, 'г', 'USDA 4600'],
    ['oil,industrial,soy,ultra lo linolenic', 884, 0, 100, 0, 'г', 'USDA 4700'],
    ['chicken,broilers or fryers,meat&skn&giblets&neck,raw', 213, 18.33, 14.83, 0.13, 'г', 'USDA 5001'],
    ['chicken,broilers or fryers,wing,meat&skn,raw', 222, 18.33, 15.97, 0, 'г', 'USDA 5100'],
    ['turkey,fryer-roasters,meat&skn,ckd,rstd', 172, 28.26, 5.72, 0, 'г', 'USDA 5200'],
    ['turkey stks,breaded,battered,fried', 279, 14.2, 16.9, 17, 'г', 'USDA 5300'],
    ['usda commodity,turkey ham,dk meat,smoked,frz', 118, 16.3, 4, 3.1, 'г', 'USDA 5600'],
    ['soup,crm of asparagus,cnd,cond', 69, 1.82, 3.26, 8.52, 'г', 'USDA 6001'],
    ['soup,crm of veg,dry,pdr', 446, 8, 24.1, 52.1, 'г', 'USDA 6101'],
    ['soup,crm of asparagus,cnd,prep w/ eq volume milk', 65, 2.55, 3.3, 6.61, 'г', 'USDA 6201'],
    ['campbell soup,campbell\'s red & white,chick w/ rice soup,cond', 56, 1.59, 1.19, 10.32, 'г', 'USDA 6309'],
    ['campbell\'s chunky soups,grilled chick veg & pasta soup', 41, 2.45, 1.02, 5.71, 'г', 'USDA 6400'],
    ['soup,veg bf,dry,mix,prep w/ h2o', 21, 1.16, 0.44, 3.17, 'г', 'USDA 6500'],
    ['campbell soup company,pace,grn taco sau', 25, 0, 0, 6.25, 'г', 'USDA 6600'],
    ['sauce,chs sau mix,dry', 438, 7.68, 18.33, 60.52, 'г', 'USDA 6720'],
    ['sauce,chs,rts', 174, 6.71, 13.29, 6.83, 'г', 'USDA 6930'],
    ['barbecue loaf,pork,beef', 173, 15.84, 8.9, 6.4, 'г', 'USDA 7001'],
    ['oscar mayer,bologna (chick,pork,bf)', 318, 10.9, 29.4, 2.4, 'г', 'USDA 7200'],
    ['turkey,pork,&bf sausage,lofat,smoked', 101, 8, 2.5, 11.54, 'г', 'USDA 7900'],
    ['cereals rte,kellogg,kellogg\'s all-bran original', 260, 13.14, 4.9, 74.24, 'г', 'USDA 8001'],
    ['cereals,crm of rice,dry', 370, 6.3, 0.5, 82.4, 'г', 'USDA 8100'],
    ['cereals,quaker,quaker multigrain oatmeal,dry', 333, 11.3, 2.58, 73.44, 'г', 'USDA 8200'],
    ['cereals rte,oat,corn&wheat squares,presweetened,maple flav', 430, 6, 9.8, 79.9, 'г', 'USDA 8305'],
    ['cereals rte,cranberry macadamia nut crl', 408, 6.64, 9.82, 76.98, 'г', 'USDA 8400'],
    ['cereals rte,malt-o-meal,frstd mini spooners', 388, 9.4, 2.08, 82.9, 'г', 'USDA 8500'],
    ['cereals rte,general mills,total,blueberry pomegranate', 353, 9.3, 3.7, 76.8, 'г', 'USDA 8600'],
    ['acerola,(west indian cherry),raw', 32, 0.4, 0.3, 7.69, 'г', 'USDA 9001'],
    ['fruit cocktail,cnd,hvy syrup,sol&liquids', 73, 0.39, 0.07, 18.91, 'г', 'USDA 9100'],
    ['oranges,raw,all comm var', 47, 0.94, 0.12, 11.75, 'г', 'USDA 9200'],
    ['rambutan,cnd,syrup pk', 82, 0.65, 0.21, 20.87, 'г', 'USDA 9301'],
    ['apple juc,cnd or btld,unswtnd,w/ added vit c', 46, 0.1, 0.13, 11.3, 'г', 'USDA 9400'],
    ['pork,frsh,enhanced,comp of fat,ckd', 585, 10.06, 60.42, 0.32, 'г', 'USDA 10000'],
    ['pork,frsh,var meats&by-products,ears,frz,raw', 234, 22.45, 15.1, 0.6, 'г', 'USDA 10100'],
    ['pork,frsh,loin,cntr rib (chops),bnless,ln,ckd,brsd', 211, 27.95, 10.14, 0, 'г', 'USDA 10200'],
    ['usda commodity,pork,cured,ham,bnless,ckd,htd', 149, 18.84, 7.62, 0, 'г', 'USDA 10802'],
    ['pork,cured,ham w/ nat juices,whl,bnless,ln & fat,unhtd', 112, 19.38, 3.43, 0.95, 'г', 'USDA 10900'],
    ['alfalfa seeds,sprouted,raw', 23, 3.99, 0.69, 2.1, 'г', 'USDA 11001'],
    ['brussels sprouts,frz,unprep', 41, 3.78, 0.41, 7.86, 'г', 'USDA 11100'],
    ['yardlong bean,ckd,bld,drnd,wo/salt', 47, 2.53, 0.1, 9.18, 'г', 'USDA 11200'],
    ['peas,edible-podded,raw', 42, 2.8, 0.2, 7.55, 'г', 'USDA 11300'],
    ['potatoes,frz,whl,unprep', 78, 2.38, 0.16, 17.47, 'г', 'USDA 11400'],
    ['succotash,(corn&limas),frz,unprep', 93, 4.31, 0.89, 19.94, 'г', 'USDA 11501'],
    ['yam,raw', 118, 1.53, 0.17, 27.88, 'г', 'USDA 11601'],
    ['amaranth leaves,ckd,bld,drnd,w/salt', 21, 2.11, 0.18, 4.11, 'г', 'USDA 11700'],
    ['mustard grns,frz,ckd,bld,drnd,w/salt', 19, 2.27, 0.25, 3.11, 'г', 'USDA 11800'],
    ['corn,sweet,white,raw', 86, 3.22, 1.18, 19.02, 'г', 'USDA 11900'],
    ['breadfruit seeds,raw', 191, 7.4, 5.59, 29.24, 'г', 'USDA 12001'],
    ['chestnuts,european,dried,peeled', 369, 5.01, 3.91, 78.43, 'г', 'USDA 12100'],
    ['formulated,wheat-based,all flavors xcpt macadamia,wo/salt', 647, 13.11, 62.3, 20.79, 'г', 'USDA 12200'],
    ['pumpkin&squash sd krnls,rstd,w/salt', 574, 29.84, 49.05, 14.71, 'г', 'USDA 12516'],
    ['macadamia nuts,dry rstd,w/salt', 716, 7.79, 76.08, 12.83, 'г', 'USDA 12632'],
    ['beef,grass-fed,strip steaks,ln,raw', 117, 23.07, 2.69, 0, 'г', 'USDA 13000'],
    ['beef,rib,shortribs,ln&fat,choic,raw', 388, 14.4, 36.23, 0, 'г', 'USDA 13147'],
    ['beef,shank crosscuts,ln,1/4"fat,choic,raw', 128, 21.75, 3.85, 0, 'г', 'USDA 13227'],
    ['beef,ground,patties,frz,ckd,brld', 295, 23.05, 21.83, 0, 'г', 'USDA 13317'],
    ['beef,rnd,bttm rnd,steak,ln & fat,0" fat,choic,ckd,brsd', 230, 32.73, 10, 0, 'г', 'USDA 13401'],
    ['beef,shldr top blade steak,bnless,ln,0" fat,all grds,ckd,gri', 196, 28.15, 9.23, 0, 'г', 'USDA 13500'],
    ['beef,shldr pot rst or steak,bnless,ln,0" fat,all grds,raw', 123, 21.64, 4.09, 0, 'г', 'USDA 13647'],
    ['beef,chuck eye rst,bnless,a bf rst,ln & fat,0",all g,raw', 180, 19.18, 11.48, 0, 'г', 'USDA 13786'],
    ['beef,comp of rtl cuts,ln&fat,1/8"fat,sel,ckd', 278, 26.63, 18.21, 0, 'г', 'USDA 13800'],
    ['beef,rnd,top rnd,steak,ln & fat,1/8" fat,sel,ckd,brld', 201, 30.63, 7.73, 0, 'г', 'USDA 13900'],
    ['campbell soup company,v8 splash smoothies,peach mango', 37, 1.22, 0, 7.76, 'г', 'USDA 14086'],
    ['beef broth&tomato juc,cnd', 37, 0.6, 0.1, 8.5, 'г', 'USDA 14114'],
    ['coffee,brewed from grounds,prep w/ tap h2o,decaffeinated', 0, 0.1, 0, 0, 'г', 'USDA 14201'],
    ['limeade,frz conc,prep w/h2o', 52, 0, 0, 13.79, 'г', 'USDA 14303'],
    ['carbonated bev,cola,contains caffeine', 37, 0.07, 0.02, 9.56, 'г', 'USDA 14400'],
    ['carbonated bev,local,othr than cola or pep,w/ na sac,wo/ caf', 0, 0, 0, 0.1, 'г', 'USDA 14537'],
    ['tea,rtd,unswtnd,wendy\'s,fast fd,wo/ ice', 1, 0.22, 0, 0, 'г', 'USDA 14601'],
    ['anchovy,european,raw', 131, 20.35, 4.84, 0, 'г', 'USDA 15001'],
    ['smelt,rainbow,ckd,dry heat', 124, 22.6, 3.1, 0, 'г', 'USDA 15100'],
    ['mackerel,king,ckd,dry heat', 134, 26, 2.56, 0, 'г', 'USDA 15200'],
    ['beans,adzuki,mature seeds,raw', 329, 19.87, 0.53, 62.9, 'г', 'USDA 16001'],
    ['peanut flour,low fat', 428, 33.8, 21.9, 31.27, 'г', 'USDA 16100'],
    ['campbell soup co.,campbell\'s brn sugar&bacon flav bkd bns', 123, 3.85, 1.92, 23.08, 'г', 'USDA 16200'],
    ['beans,adzuki,mature sd,ckd,bld,w/salt', 128, 7.52, 0.1, 24.77, 'г', 'USDA 16302'],
    ['pigeon peas (red gm),mature seeds,ckd,bld,w/salt', 121, 6.76, 0.38, 23.25, 'г', 'USDA 16402'],
    ['loma linda little links,cnd,unprep', 221, 19.4, 13.5, 5.5, 'г', 'USDA 16500'],
    ['lamb,dom,comp of rtl cuts,ln&fat,1/4"fat,choic,raw', 267, 16.88, 21.59, 0, 'г', 'USDA 17001'],
    ['veal,leg (top rnd),ln,ckd,brsd', 203, 36.71, 5.09, 0, 'г', 'USDA 17100'],
    ['lamb,var meats&by-products,liver,ckd,brsd', 220, 30.57, 8.81, 2.53, 'г', 'USDA 17200'],
    ['lamb,aus,imp,frsh,leg,sirloin half,bnless,ln,1/8"fat,raw', 138, 20.48, 5.64, 0, 'г', 'USDA 17300'],
    ['bagel,pln,tstd, enr w/ca prop(include onion,poppy,sesame)', 257, 10.02, 1.62, 50.5, 'г', 'USDA 18001'],
    ['coffeecake,cinn w/crumb topping,dry mix', 436, 4.8, 12, 77.7, 'г', 'USDA 18107'],
    ['cookies,oatmeal,commly prep,spl dietary', 449, 4.8, 18, 69.9, 'г', 'USDA 18200'],
    ['pancakes,whole-wheat,dry mix,incomplete,prep', 208, 8.5, 6.5, 29.4, 'г', 'USDA 18300'],
    ['crackers,matzo,egg&onion', 391, 10, 3.9, 77.1, 'г', 'USDA 18400'],
    ['kellogg,kellogg\'s eggo,banana bread waffles', 272, 6.8, 9.5, 41.6, 'г', 'USDA 18500'],
    ['george weston baker,brownberry sage & onion stuffing mix,dry', 390, 13.3, 5.1, 72.7, 'г', 'USDA 18603'],
    ['crackers,chs,sandwich-type w/ chs filling', 490, 8.92, 24.41, 58.76, 'г', 'USDA 18927'],
    ['beef jerky,chopd&formed', 410, 33.2, 25.6, 11, 'г', 'USDA 19002'],
    ['candies,fudge,choc,prepared-from-recipe', 411, 2.39, 10.41, 76.44, 'г', 'USDA 19100'],
    ['puddings,vanilla,rte', 130, 1.45, 3.78, 22.6, 'г', 'USDA 19201'],
    ['jellies', 266, 0.15, 0.02, 69.95, 'г', 'USDA 19300'],
    ['banana chips', 519, 2.3, 33.6, 58.4, 'г', 'USDA 19400'],
    ['taro chips', 498, 2.3, 24.9, 68.1, 'г', 'USDA 19524'],
    ['candies,semisweet choc,made w/butter', 477, 4.2, 29.7, 63.4, 'г', 'USDA 19701'],
    ['corn cakes,very lo na', 387, 8.1, 2.4, 83.4, 'г', 'USDA 19800'],
    ['chocolate,dk,45- 59% cacao sol', 546, 4.88, 31.28, 61.17, 'г', 'USDA 19902'],
    ['amaranth,unckd', 371, 13.56, 7.02, 65.25, 'г', 'USDA 20001'],
    ['macaroni,cooked,enriched', 158, 5.8, 0.93, 30.86, 'г', 'USDA 20100'],
    ['macaroni,protein-fortified,dry,enr,(n x 6.25)', 374, 21.78, 2.23, 65.65, 'г', 'USDA 20301'],
    ['macaroni,ckd,unenr', 158, 5.8, 0.93, 30.86, 'г', 'USDA 20400'],
    ['noodles,egg,ckd,unenr,w/ salt', 138, 4.54, 2.07, 25.16, 'г', 'USDA 20510'],
    ['spaghetti,protein-fortified,dry,enr (n x 6.25)', 374, 21.78, 2.23, 65.65, 'г', 'USDA 20622'],
    ['breakfast items,biscuit w/egg&sausage', 312, 11.13, 20.77, 21.05, 'г', 'USDA 21005'],
    ['fst foods, potato, frnch fried in veg oil', 314, 3.76, 16.12, 38.44, 'г', 'USDA 21138'],
    ['ft fds, hambrger; sin, lrg patty; w/ condmnts, veg, mayo', 226, 11.34, 12.37, 17.33, 'г', 'USDA 21390'],
    ['light ice crm,soft serve,blended w/ milk choc candies', 182, 4.02, 6.46, 26.82, 'г', 'USDA 21412'],
    ['kashi pizza,mushroom trio & spinach', 222, 12.7, 8.3, 24.6, 'г', 'USDA 21500'],
    ['morningstar farms garden veggie patties,frz,unprep', 176, 17.8, 5.6, 13.7, 'г', 'USDA 22118'],
    ['macaroni & chs,cnd entree', 82, 3.38, 2.46, 11.52, 'г', 'USDA 22247'],
    ['spaghetti w/ meat sau,frz entree', 90, 5.05, 1.01, 15.24, 'г', 'USDA 22401'],
    ['pasta w/sliced franks in tomato sau,cnd entree', 90, 4.37, 2.38, 12.7, 'г', 'USDA 22522'],
    ['ravioli,cheese-filled,cnd', 79, 2.48, 1.45, 13.64, 'г', 'USDA 22899'],
    ['ravioli,meat-filled,w/ tomato sau or meat sau,cnd', 99, 3.41, 3.41, 13.73, 'г', 'USDA 22900'],
    ['beef,shldr pot rst or stk,bnls,ln & fat,0" fat,all grds,r', 130, 21.39, 4.97, 0, 'г', 'USDA 23000'],
    ['beef,rib eye stk,bnles,lip-on,ln,1/8" fat,all grds,ckd,grld', 207, 27.97, 10.57, 0, 'г', 'USDA 23100'],
    ['beef,rib eye rst,bnles,lip-on,ln & fat,1/8" fat,sel,ckd,rstd', 277, 24.85, 19.68, 0, 'г', 'USDA 23200'],
    ['usda commodity,bf patties w/vpp,frz,ckd', 247, 15.64, 16.94, 7.89, 'г', 'USDA 23501'],
    ['beef,tenderloin,steak,ln,1/8" fat,all grds,ckd,brld', 200, 29.04, 8.39, 0, 'г', 'USDA 23600'],
    ['popcorn,oil-popped,lofat', 402, 10.72, 6.1, 76.04, 'г', 'USDA 25000'],
    ['soup,egg drop,chinese restaurant', 27, 1.16, 0.61, 4.29, 'г', 'USDA 27000'],
    ['campbell soup company,tomato juc', 21, 0.82, 0, 4.12, 'г', 'USDA 31001'],
    ['agutuk,fish/berry w/ seal oil (ice cream) (alaska native)', 353, 3.4, 31.8, 13.4, 'г', 'USDA 35001'],
    ['mush,blue corn w/ ash (navajo)', 54, 0.66, 0.49, 11.74, 'г', 'USDA 35130'],
    ['prairie turnips,raw (northern plains indians)', 156, 2.62, 0.36, 35.67, 'г', 'USDA 35200'],
    ['syrups,grenadine', 268, 0, 0, 66.91, 'г', 'USDA 42040'],
    ['cereals rte,marshmllw alpha-bits', 398, 5.9, 3.3, 86.7, 'г', 'USDA 42100'],
    ['papad', 371, 25.56, 3.25, 59.87, 'г', 'USDA 42200'],
    ['cheese,muenster,low fat', 271, 24.7, 17.6, 3.5, 'г', 'USDA 42303'],
    ['salad drsng,caesar drsng,reg', 542, 2.17, 57.85, 3.3, 'г', 'USDA 43015'],
    ['breakfast bars,oats,sugar,raisins,cocnt (incl granola bar)', 464, 9.8, 17.6, 66.7, 'г', 'USDA 43100'],
    ['beverage,inst brkfst pdr,choc,not recon', 357, 19.9, 1.4, 66.2, 'г', 'USDA 43205'],
    ['cereals,nestum,prep w/h2o', 73, 1.41, 0.23, 16.22, 'г', 'USDA 43306'],
    ['coffee,dry,pdr,w/ whtnr,red cal', 509, 1.96, 29.1, 59.94, 'г', 'USDA 43401'],
    ['ice crm bar,choc or caramel covered,w/nuts', 323, 4.4, 20.2, 30.9, 'г', 'USDA 43506'],
    ['oil,corn,peanut,and olive', 884, 0, 100, 0, 'г', 'USDA 44005'],
    ['jellies,red sugar,home preserved', 179, 0.3, 0.03, 46.1, 'г', 'USDA 44110'],
    ['puddings,choc flavor,lo cal,reg,dry mix', 365, 10.08, 3, 74.42, 'г', 'USDA 44258'],
    ['vital wheat gluten', 370, 75.16, 1.85, 13.79, 'г', 'USDA 48052'],
    ['frog legs,raw', 73, 16.4, 0.3, 0, 'г', 'USDA 80200'],
    ['mackerel,salted', 305, 18.5, 25.1, 0, 'г', 'USDA 83110'],
    ['scallop,(bay&sea),ckd,stmd', 111, 20.54, 0.84, 5.41, 'г', 'USDA 90240'],
    ['snail,raw', 90, 16.1, 1.4, 2, 'г', 'USDA 90560'],
    ['turtle,green,raw', 89, 19.8, 0.5, 0, 'г', 'USDA 93600'],
    ['butter,whipped,with salt', 717, 0.85, 81.11, 0.06, 'г', 'USDA 1002'],
    ['milk,choc,fluid,comm,red fat', 76, 2.99, 1.9, 12.13, 'г', 'USDA 1103'],
    ['milk,choc,fluid,comm,red fat,w/ added ca', 78, 2.99, 1.9, 12.13, 'г', 'USDA 1202'],
    ['anise seed', 337, 17.6, 15.9, 50.02, 'г', 'USDA 2002'],
    ['child formula,mead johnson,portagen,w/ iron,prep from pdr', 88, 3.33, 4.48, 8.57, 'г', 'USDA 3820'],
    ['lard', 902, 0, 100, 0, 'г', 'USDA 4002'],
    ['salad drsng,french drsng,comm,reg', 457, 0.77, 44.81, 15.58, 'г', 'USDA 4120'],
    ['oil,cttnsd,salad or cooking', 884, 0, 100, 0, 'г', 'USDA 4502'],
    ['butter,lt,stk,w/salt', 509, 3.3, 55.1, 0, 'г', 'USDA 4601'],
    ['oil,industrial,soy,fully hydr', 884, 0, 100, 0, 'г', 'USDA 4701'],
    ['chicken,broiler or fryer,meat&skn&giblets&neck,fried,batter', 291, 22.84, 17.53, 9.03, 'г', 'USDA 5002'],
    ['chicken,broilers or fryers,wing,meat&skn,ckd,fried,batter', 324, 19.87, 21.81, 10.94, 'г', 'USDA 5101'],
    ['turkey,fryer-roasters,meat only,raw', 110, 22.32, 1.58, 0, 'г', 'USDA 5201'],
    ['poultry,mechanically deboned,from backs&necks w/skn,raw', 272, 11.39, 24.73, 0, 'г', 'USDA 5301'],
    ['emu,ground,raw', 134, 22.77, 4.03, 0, 'г', 'USDA 5621'],
    ['soup,black bean,cnd,cond', 91, 4.83, 1.32, 15.42, 'г', 'USDA 6002'],
    ['sauce,chs,dry,pdr', 448, 22.69, 25.44, 33.66, 'г', 'USDA 6103'],
    ['soup,chick veg w/potato&chs,chunky,rts', 65, 1.16, 4.46, 5.2, 'г', 'USDA 6208'],
    ['campbell soup,campbell\'s red&white,chick won ton soup,cond', 40, 2.38, 0.79, 6.35, 'г', 'USDA 6311'],
    ['soup,crm of asparagus,cnd,prep w/ eq volume h2o', 35, 0.94, 1.68, 4.38, 'г', 'USDA 6401'],
    ['campbell\'s red & white - microwaveable bowls,chick rice soup', 30, 0.82, 0.41, 5.71, 'г', 'USDA 6502'],
    ['campbell soup company,pace,lime & garlic chunky salsa', 38, 0, 0, 9.38, 'г', 'USDA 6601'],
    ['soup,chick corn chowder,chunky,rts,single brand', 99, 3.1, 6.3, 7.5, 'г', 'USDA 6725'],
    ['sauce,pasta,spaghetti/marinara,rts', 49, 1.41, 1.48, 7.53, 'г', 'USDA 6931'],
    ['sausage  berliner  pork  bf', 230, 15.27, 17.2, 2.59, 'г', 'USDA 7004'],
    ['oscar mayer,bologna (beef)', 316, 11.05, 29.1, 2.45, 'г', 'USDA 7201'],
    ['usda commodity,pork,sausage,bulk/links/patties,frz,ckd', 267, 19.76, 20.26, 0, 'г', 'USDA 7901'],
    ['cereals rte,post,alpha-bits', 385, 8.1, 3.8, 83.7, 'г', 'USDA 8002'],
    ['cereals,crm of rice,ckd w/h2o,wo/salt', 52, 0.9, 0.1, 11.4, 'г', 'USDA 8101'],
    ['cereals rte,general mills,oatmeal crisp,crunchy almond', 393, 9.8, 6.7, 78.9, 'г', 'USDA 8202'],
    ['cereals rte,kellogg,kellogg\'s honey crunch corn flakes', 385, 6.8, 1.9, 87, 'г', 'USDA 8309'],
    ['cereals,quaker,quick oats,dry', 371, 13.7, 6.87, 68.18, 'г', 'USDA 8402'],
    ['cereals rte,malt-o-meal,fruity dyno-bites', 404, 3.9, 3.15, 90.1, 'г', 'USDA 8501'],
    ['cereals rte,general mills,wheaties,fuel', 375, 6, 5.8, 82.8, 'г', 'USDA 8601'],
    ['acerola juice,raw', 23, 0.4, 0.3, 4.8, 'г', 'USDA 9002'],
    ['fruit cocktail,cnd,ex hvy syrup,sol&liquids', 88, 0.39, 0.07, 22.89, 'г', 'USDA 9101'],
    ['oranges,raw,california,valencias', 49, 1.04, 0.3, 11.89, 'г', 'USDA 9201'],
    ['raspberries,raw', 52, 1.2, 0.65, 11.94, 'г', 'USDA 9302'],
    ['applesauce,cnd,unswtnd,w/ vit c', 42, 0.17, 0.1, 11.27, 'г', 'USDA 9401'],
    ['pork,frsh,carcass,ln&fat,raw', 376, 13.91, 35.07, 0, 'г', 'USDA 10001'],
    ['pork,frsh,var meats&by-products,ears,frz,ckd,simmrd', 166, 15.95, 10.8, 0.2, 'г', 'USDA 10101'],
    ['pork,frsh,loin,cntr rib (chops),bnless,ln,ckd,brld', 216, 29.46, 10.05, 0, 'г', 'USDA 10201'],
    ['usda commodity,pork,ground,fine/coarse,frz,ckd', 265, 23.55, 18.19, 0, 'г', 'USDA 10803'],
    ['pork,cured,ham w/ nat juices,spirl slce,bnles,ln & fat,unhtd', 129, 18.66, 5.75, 0.69, 'г', 'USDA 10901'],
    ['amaranth leaves,raw', 23, 2.46, 0.33, 4.02, 'г', 'USDA 11003'],
    ['brussels sprouts,frz,ckd,bld,drnd,wo/salt', 42, 3.64, 0.39, 8.32, 'г', 'USDA 11101'],
    ['cowpeas,leafy tips,raw', 29, 4.1, 0.25, 4.82, 'г', 'USDA 11201'],
    ['peas,edible-podded,bld,drnd,wo/ salt', 42, 3.27, 0.23, 7.05, 'г', 'USDA 11301'],
    ['potatoes,frz,whl,ckd,bld,drnd,wo/salt', 65, 1.98, 0.13, 14.52, 'г', 'USDA 11401'],
    ['succotash,(corn&limas),frz,ckd,bld,drnd,wo/salt', 93, 4.31, 0.89, 19.95, 'г', 'USDA 11502'],
    ['yam,ckd,bld,drnd,or bkd,wo/salt', 116, 1.49, 0.14, 27.48, 'г', 'USDA 11602'],
    ['arrowhead,ckd,bld,drnd,w/salt', 78, 4.49, 0.1, 16.14, 'г', 'USDA 11701'],
    ['mustard spinach,(tendergreen),ckd,bld,drnd,w/salt', 16, 1.7, 0.2, 2.8, 'г', 'USDA 11801'],
    ['corn,swt,white,ckd,bld,drnd,wo/salt', 97, 3.34, 1.41, 21.71, 'г', 'USDA 11901'],
    ['breadfruit seeds,boiled', 168, 5.3, 2.3, 32, 'г', 'USDA 12003'],
    ['chestnuts,european,bld&stmd', 131, 2, 1.38, 27.76, 'г', 'USDA 12101'],
    ['sesame sd krnls,dried (decort)', 631, 20.45, 61.21, 11.73, 'г', 'USDA 12201'],
    ['sesame sd krnls,tstd,w/salt (decort)', 567, 16.96, 48, 26.04, 'г', 'USDA 12529'],
    ['mixed nuts,dry rstd,w/pnuts,w/salt', 594, 17.3, 51.45, 25.35, 'г', 'USDA 12635'],
    ['beef,carcass,ln&fat,choic,raw', 291, 17.32, 24.05, 0, 'г', 'USDA 13001'],
    ['beef,rib,shortribs,ln&fat,choic,ckd,brsd', 471, 21.57, 41.98, 0, 'г', 'USDA 13148'],
    ['beef,shank crosscuts,ln,1/4"fat,choic,ckd,simmrd', 201, 33.68, 6.36, 0, 'г', 'USDA 13228'],
    ['beef,var meats&by-products,brain,raw', 143, 10.86, 10.3, 1.05, 'г', 'USDA 13318'],
    ['beef,rnd,bttm rnd,rst,ln & fat,0" fat,choic,ckd,rstd', 199, 26.76, 9.37, 0, 'г', 'USDA 13402'],
    ['beef,shldr top blade steak,bnless,ln,0" fat,choic,ckd,grille', 202, 28.28, 9.83, 0, 'г', 'USDA 13501'],
    ['beef,shldr pot rst or steak,bnless,ln,0" fat,choic,raw', 125, 21.45, 4.35, 0.11, 'г', 'USDA 13648'],
    ['beef,chuck eye rst,bnls,a bf rst,ln & fat,0" fat,choic,raw', 185, 19.14, 12.02, 0, 'г', 'USDA 13788'],
    ['beef,comp of rtl cuts,ln&fat,1/8"fat,prime,raw', 265, 18.72, 20.49, 0, 'г', 'USDA 13801'],
    ['beef,rnd,top rnd,ln&fat,1/8"fat,prime,raw', 173, 22.24, 8.67, 0, 'г', 'USDA 13901'],
    ['campbell soup company,v8 splash smoothies,strawberry banana', 37, 1.22, 0, 8.16, 'г', 'USDA 14087'],
    ['mixed veg & fruit juc drk,w/ added nutr', 29, 0.04, 0.01, 7.47, 'г', 'USDA 14119'],
    ['coffee,brewed,espresso,rest-prep,decaffeinated', 0, 0.1, 0.18, 0, 'г', 'USDA 14202'],
    ['malt beverage', 37, 0.21, 0.12, 8.05, 'г', 'USDA 14305'],
    ['fruit punch juc drk,frz conc', 175, 0.3, 0.7, 43.1, 'г', 'USDA 14405'],
    ['cocoa mix,w/ aspt,lo cal,pdr,w/ add ca p,wo/ add na or vit a', 359, 25.1, 3, 58, 'г', 'USDA 14538'],
    ['water,non-carbonated,fruit flavors,swtnd w/ lo cal swtnr', 1, 0, 0, 0.15, 'г', 'USDA 14604'],
    ['anchovy,european,cnd in oil,drnd sol', 210, 28.89, 9.71, 0, 'г', 'USDA 15002'],
    ['snapper,mixed species,raw', 100, 20.51, 1.34, 0, 'г', 'USDA 15101'],
    ['mackerel,pacific&jack,mxd sp,ckd,dry heat', 201, 25.73, 10.12, 0, 'г', 'USDA 15201'],
    ['beans,adzuki,mature seeds,ckd,bld,wo/salt', 128, 7.52, 0.1, 24.77, 'г', 'USDA 16002'],
    ['pigeon peas (red gm),mature seeds,raw', 343, 21.7, 1.49, 62.78, 'г', 'USDA 16101'],
    ['campbell soup company,campbell\'s pork & bns', 108, 4.62, 1.15, 19.23, 'г', 'USDA 16201'],
    ['beans,black,mature seeds,ckd,bld,w/salt', 132, 8.86, 0.54, 23.71, 'г', 'USDA 16315'],
    ['soybeans,mature seeds,ckd,bld,w/salt', 173, 16.64, 8.97, 9.93, 'г', 'USDA 16409'],
    ['loma linda lofat big franks,cnd,unprep', 154, 23.1, 4.7, 4.9, 'г', 'USDA 16502'],
    ['lamb,dom,comp of rtl cuts,ln&fat,1/4"fat,choic,ckd', 294, 24.52, 20.94, 0, 'г', 'USDA 17002'],
    ['veal,leg (top rnd),ln,ckd,pan-fried,breaded', 216, 28.41, 6.27, 9.84, 'г', 'USDA 17101'],
    ['lamb,var meats&by-products,liver,ckd,pan-fried', 238, 25.53, 12.65, 3.78, 'г', 'USDA 17201'],
    ['lamb,aus,imp,frsh,leg,sirl half,bnless,ln,1/8"fat,ckd,rstd', 215, 27.75, 10.65, 0, 'г', 'USDA 17301'],
    ['bagels,pln,tstd,enr w/ca prop (includes onion,poppy,sesame)', 288, 11.14, 1.72, 57.11, 'г', 'USDA 18002'],
    ['cake,german choc,dry mix,pudding-type', 401, 4, 9.5, 80.1, 'г', 'USDA 18112'],
    ['cookies,pnut butter sndwch,spl dietary', 535, 10, 34, 50.8, 'г', 'USDA 18201'],
    ['pie crust,cookie-type,prep from recipe,graham cracker,bkd', 494, 4.2, 24.9, 65.2, 'г', 'USDA 18330'],
    ['pie crust,cookie-type,prep from recipe,vanilla wafer,chilled', 531, 3.7, 36.2, 50.2, 'г', 'USDA 18401'],
    ['kellogg,kellogg\'s nutri-grain crl bars,mxd berry', 370, 4.3, 7.6, 72.8, 'г', 'USDA 18501'],
    ['keebler,keebler choc graham selects', 465, 7.1, 16.6, 71.8, 'г', 'USDA 18608'],
    ['usda cmdty,bakery,flr mix', 400, 8.47, 12.9, 62.53, 'г', 'USDA 18930'],
    ['corn-based,extruded,chips,pln', 518, 6.03, 28.41, 63.01, 'г', 'USDA 19003'],
    ['candies,fudge,choc,w/ nuts,prepared-from-recipe', 461, 4.38, 18.93, 67.93, 'г', 'USDA 19101'],
    ['puddings,vanilla,dry mix,inst', 377, 0, 0.6, 92.9, 'г', 'USDA 19202'],
    ['candies,fudge,choc marshmllw,w/ nuts,prepared-by-recipe', 474, 3.24, 21.11, 67.69, 'г', 'USDA 19301'],
    ['cornnuts,barbecue-flavor', 436, 9, 14.3, 71.7, 'г', 'USDA 19401'],
    ['gelatin dssrt,dry mix,w/ added vit c,sodium-citrate & salt', 381, 7.8, 0, 90.5, 'г', 'USDA 19702'],
    ['snacks,corn-based,extrdd,puffs or twists,cheese-flavor,unenr', 558, 5.76, 35.76, 54.1, 'г', 'USDA 19802'],
    ['chocolate,dk,60-69% cacao sol', 579, 6.12, 38.31, 52.42, 'г', 'USDA 19903'],
    ['amaranth grain,ckd', 102, 3.8, 1.58, 18.69, 'г', 'USDA 20002'],
    ['macaroni,protein-fortified,dry,enr,(n x 5.70)', 375, 19.86, 2.23, 67.56, 'г', 'USDA 20101'],
    ['macaroni,protein-fortified,ckd,enr,(n x 6.25)', 164, 8.86, 0.21, 30.88, 'г', 'USDA 20302'],
    ['noodles,egg,dry,unenr', 384, 14.16, 4.44, 71.27, 'г', 'USDA 20409'],
    ['spaghetti,ckd,unenr,w/ salt', 157, 5.8, 0.93, 30.59, 'г', 'USDA 20521'],
    ['wheat flr,white (industrial),9% prot,bleached,enr', 367, 8.89, 1.43, 77.32, 'г', 'USDA 20623'],
    ['entrees,crab cake', 266, 18.75, 17.25, 8.52, 'г', 'USDA 21046'],
    ['side dishes,potato salad', 114, 1.53, 6.03, 13.53, 'г', 'USDA 21140'],
    ['light ice crm,soft serve,blended w/ cookie pieces', 169, 3.97, 5.66, 25.55, 'г', 'USDA 21413'],
    ['kashi pizza,margherita', 230, 12.8, 8.4, 25.7, 'г', 'USDA 21501'],
    ['morningstar farms grillers burger style rec crmbl,frz,unprep', 140, 17.8, 4.3, 8.3, 'г', 'USDA 22120'],
    ['turkey pot pie,frz entree', 176, 6.5, 8.8, 17.7, 'г', 'USDA 22528'],
    ['tortellini,pasta w/ chs filling,fresh-refrigerated', 307, 13.5, 7.23, 47, 'г', 'USDA 22901'],
    ['beef,shrt loin,prtrhs steak,ln&fat,1/8"fat,all grds,raw', 247, 18.8, 18.51, 0, 'г', 'USDA 23001'],
    ['beef,rib eye rst,bone-in,lip-on,ln,1/8" fat,choic,ckd,rstd', 240, 27.18, 14.55, 0, 'г', 'USDA 23101'],
    ['beef,rib eye stk/rst,bnls,lip-on,ln & fat,1/8" fat,al grd,rw', 244, 18.85, 18.73, 0, 'г', 'USDA 23201'],
    ['usda commodity,bf,ground bulk/coarse ground,frz,ckd', 259, 26.06, 16.34, 0, 'г', 'USDA 23502'],
    ['beef,tenderloin,steak,ln,1/8" fat,all grds,raw', 153, 22.12, 6.52, 0, 'г', 'USDA 23601'],
    ['snacks,popcorn,unpopped krnls', 375, 10.87, 4.31, 74, 'г', 'USDA 25002'],
    ['soup,hot & sour,chinese restaurant', 39, 2.58, 1.21, 4.35, 'г', 'USDA 27001'],
    ['campbell soup company,tomato juc,lo na', 21, 0.82, 0, 4.12, 'г', 'USDA 31002'],
    ['agutuk,meat-caribou (alaskan ice cream) (alaska native)', 258, 21.7, 18.6, 0.9, 'г', 'USDA 35003'],
    ['cornmeal,blue (navajo)', 398, 10.4, 5.44, 76.93, 'г', 'USDA 35131'],
    ['prairie turnips,bld (northern plains indians)', 129, 1.64, 0.32, 29.99, 'г', 'USDA 35201'],
    ['fruit-flavored drk,dry pdr mix,lo cal,w/ asprt', 217, 0.45, 0.04, 86.85, 'г', 'USDA 42055'],
    ['imitation chs,american or cheddar,lo chol', 390, 25, 32, 1, 'г', 'USDA 42117'],
    ['rice cake,cracker (incl hain mini rice cakes)', 392, 7.1, 4.3, 81.1, 'г', 'USDA 42204'],
    ['cheese,mozzarella,non-fat', 141, 31.7, 0, 3.5, 'г', 'USDA 42304'],
    ['salad dressing,coleslaw', 390, 0.9, 33.4, 23.8, 'г', 'USDA 43016'],
    ['pretzels,soft', 338, 8.2, 3.1, 69.39, 'г', 'USDA 43109'],
    ['bacon bits,meatless', 476, 32, 25.9, 28.6, 'г', 'USDA 43212'],
    ['potatoes,cnd,drnd sol,no salt', 62, 1.4, 0.2, 13.6, 'г', 'USDA 43311'],
    ['cranberry-apple juc drk,lo cal,w/vit c', 19, 0.1, 0, 4.7, 'г', 'USDA 43404'],
    ['frankfurter,lo na', 312, 12, 28.51, 1.8, 'г', 'USDA 43507'],
    ['sweeteners,tabletop,fructose,liq', 279, 0, 0, 76.1, 'г', 'USDA 44018'],
    ['pie fillings,blueberry,cnd', 181, 0.41, 0.2, 44.38, 'г', 'USDA 44158'],
    ['puddings,all flavors xcpt choc,lo cal,reg,dry mix', 351, 1.6, 0.1, 86.04, 'г', 'USDA 44259'],
    ['butter oil,anhydrous', 876, 0.28, 99.48, 0, 'г', 'USDA 1003'],
    ['milk,choc,fluid,comm,lowfat,w/ added vit a & vitamin d', 63, 3.24, 1, 10.44, 'г', 'USDA 1104'],
    ['yogurt,fruit,lofat,w/lo cal sweetener', 105, 4.86, 1.41, 18.6, 'г', 'USDA 1203'],
    ['spices,basil,dried', 233, 22.98, 4.07, 47.75, 'г', 'USDA 2003'],
    ['in for, m john, enf, enfac lip, with ir, po, wi ara and dh', 514, 12.5, 27, 56, 'г', 'USDA 3849'],
    ['salad drsng,kraft mayo lt mayo', 334, 0.6, 32.9, 8.5, 'г', 'USDA 4011'],
    ['veg oil sprd,unspec oils,approx 37% fat,w/ salt', 339, 0.51, 37.77, 0.66, 'г', 'USDA 4128'],
    ['oil,sunflower,linoleic,(approx. 65%)', 884, 0, 100, 0, 'г', 'USDA 4506'],
    ['butter,lt,stk,wo/salt', 499, 3.3, 55.1, 0, 'г', 'USDA 4602'],
    ['oil,industrial,cttnsd,fully hydr', 884, 0, 100, 0, 'г', 'USDA 4702'],
    ['chicken,broilers or fryers,meat&skn&giblets&neck,fried,flr', 272, 28.57, 15.27, 3.27, 'г', 'USDA 5003'],
    ['chicken,broilers or fryers,wing,meat&skn,ckd,fried,flr', 321, 26.11, 22.16, 2.39, 'г', 'USDA 5102'],
    ['turkey,fryer-roasters,meat only,ckd,rstd', 150, 29.56, 2.63, 0, 'г', 'USDA 5202'],
    ['poultry,mechanically deboned,from backs&necks wo/skn,raw', 199, 13.79, 15.48, 0, 'г', 'USDA 5302'],
    ['emu,ground,ckd,pan-broiled', 163, 28.43, 4.65, 0, 'г', 'USDA 5622'],
    ['campbell,campbell\'s red & white,beefy mushroom soup,cond', 40, 2.38, 1.59, 4.76, 'г', 'USDA 6003'],
    ['campbell\'s red & white,batman fun shapes soup,cond', 56, 2.38, 1.59, 7.94, 'г', 'USDA 6105'],
    ['campbell\'s red&white,98% fat free crm of broccoli soup,cond', 56, 1.61, 1.61, 8.06, 'г', 'USDA 6209'],
    ['campbell,campbell\'s red & white,crm of asparagus soup,cond', 89, 1.61, 5.65, 7.26, 'г', 'USDA 6312'],
    ['soup,black bean,cnd,prep w/ eq volume h2o', 46, 2.42, 0.66, 7.71, 'г', 'USDA 6402'],
    ['campbell\'s red & white - mcrwveable bowls,creamy tomato soup', 64, 1.22, 2.04, 10.2, 'г', 'USDA 6503'],
    ['campbell soup company,pace,organic picante sau', 25, 0, 0, 6.25, 'г', 'USDA 6602'],
    ['soup,chick mushroom chowder,chunky,rts,single brand', 80, 3, 4.4, 7.1, 'г', 'USDA 6726'],
    ['campbell soup comp,prego pasta,traditional italian sau,rts', 54, 1.54, 1.15, 10, 'г', 'USDA 6932'],
    ['blood sausage', 379, 14.6, 34.5, 1.29, 'г', 'USDA 7005'],
    ['oscar mayer,bologna (beef light)', 200, 11.75, 14.5, 5.6, 'г', 'USDA 7202'],
    ['frankfurter,bf,pork,& turkey,fat free', 109, 12.5, 1.59, 11.21, 'г', 'USDA 7905'],
    ['cereals rte,kellogg,kellogg\'s appl jacks', 366, 5, 1.9, 88.2, 'г', 'USDA 8003'],
    ['cereals,crm of wheat,reg,10 minute cooking,dry', 370, 10.5, 1.5, 76.5, 'г', 'USDA 8102'],
    ['cereals rte,chocolate-flavored frstd puffed corn', 405, 3.34, 3.5, 87.2, 'г', 'USDA 8204'],
    ['cereals,quaker,hominy grits,white,quick,dry', 347, 8.53, 1.36, 79.16, 'г', 'USDA 8314'],
    ['cereals rte,malt-o-meal,frstd flakes', 387, 5, 0.4, 90.9, 'г', 'USDA 8409'],
    ['cereals rte,nature\'s path,optimum', 345, 14.55, 4.55, 73.37, 'г', 'USDA 8502'],
    ['cereals rte,kellogg,kellogg\'s spl k,cinn pecan', 384, 7.5, 6, 81.3, 'г', 'USDA 8602'],
    ['apples,raw,with skin', 52, 0.26, 0.17, 13.81, 'г', 'USDA 9003'],
    ['fruit salad,cnd,h2o pk,sol&liquids', 30, 0.35, 0.07, 7.87, 'г', 'USDA 9102'],
    ['oranges,raw,navels', 49, 0.91, 0.15, 12.54, 'г', 'USDA 9202'],
    ['raspberries,cnd,red,hvy syrup pk,sol&liquids', 91, 0.83, 0.12, 23.36, 'г', 'USDA 9304'],
    ['applesauce,cnd,swtnd,w/salt', 76, 0.18, 0.18, 19.91, 'г', 'USDA 9402'],
    ['pork,frsh,comp of rtl cuts (leg,loin,shldr),ln,raw', 134, 21.2, 4.82, 0, 'г', 'USDA 10002'],
    ['pork,frsh,var meats&by-products,feet,raw', 212, 23.16, 12.59, 0, 'г', 'USDA 10102'],
    ['pork,frsh,loin,cntr rib (chops),bnless,ln,ckd,pan-fried', 224, 27.68, 11.8, 0, 'г', 'USDA 10202'],
    ['usda commodity,pork,cured,ham,bnless,ckd,unhtd', 133, 17.44, 6.16, 0.69, 'г', 'USDA 10804'],
    ['pork,cured,ham w/ nat juices,slice,bone-in,ln & fat,unhtd', 159, 22.82, 7.4, 0.17, 'г', 'USDA 10902'],
    ['amaranth leaves,ckd,bld,drnd,wo/salt', 21, 2.11, 0.18, 4.11, 'г', 'USDA 11004'],
    ['burdock root,raw', 72, 1.53, 0.15, 17.34, 'г', 'USDA 11104'],
    ['cowpeas,leafy tips,ckd,bld,drnd,wo/salt', 22, 4.67, 0.1, 2.8, 'г', 'USDA 11202'],
    ['peas,edible-podded,frz,unprep', 42, 2.8, 0.3, 7.2, 'г', 'USDA 11302'],
    ['potatoes,french fr,all types,salt added in proc,frz,unprep', 147, 2.24, 4.66, 24.81, 'г', 'USDA 11402'],
    ['swamp cabbage,(skunk cabbage),raw', 19, 2.6, 0.2, 3.14, 'г', 'USDA 11503'],
    ['yambean (jicama),raw', 38, 0.72, 0.09, 8.82, 'г', 'USDA 11603'],
    ['artichokes,(globe or french),ckd,bld,drnd,w/salt', 51, 2.89, 0.34, 11.39, 'г', 'USDA 11702'],
    ['new zealand spinach,ckd,bld,drnd,w/salt', 12, 1.3, 0.17, 2.13, 'г', 'USDA 11802'],
    ['corn,swt,white,ckd,bld,drnd,w/salt', 97, 3.34, 1.41, 21.71, 'г', 'USDA 11902'],
    ['seeds,breadnut tree seeds,raw', 217, 5.97, 0.99, 46.28, 'г', 'USDA 12004'],
    ['coconut meat,raw', 354, 3.33, 33.49, 15.23, 'г', 'USDA 12104'],
    ['chestnuts,japanese,raw', 154, 2.25, 0.53, 34.91, 'г', 'USDA 12202'],
    ['sunflower sd krnls,dry rstd,w/salt', 582, 19.33, 49.8, 24.07, 'г', 'USDA 12537'],
    ['nuts,mxd nuts,oil rstd,w/ pnuts,w/ salt added', 607, 20.04, 53.95, 21.05, 'г', 'USDA 12637'],
    ['beef,carcass,ln&fat,sel,raw', 278, 17.48, 22.55, 0, 'г', 'USDA 13002'],
    ['beef,rib,shortribs,ln only,choic,raw', 173, 19.05, 10.19, 0, 'г', 'USDA 13149'],
    ['beef,rib eye,sml end (ribs 10-12),ln,0" fat,sel,raw', 149, 21.17, 6.57, 0, 'г', 'USDA 13284'],
    ['beef,var meats&by-products,brain,ckd,pan-fried', 196, 12.57, 15.83, 0, 'г', 'USDA 13319'],
    ['beef,rnd,bttm rnd,steak,ln & fat,0" fat,sel,ckd,brsd', 217, 34.39, 7.72, 0, 'г', 'USDA 13404'],
    ['beef,shldr top blade steak,bnless,ln,0" fat,sel,ckd,grilled', 187, 27.96, 8.34, 0, 'г', 'USDA 13502'],
    ['beef,shldr pot rst or steak,bnless,ln,0" fat,sel,raw', 121, 21.93, 3.7, 0, 'г', 'USDA 13649'],
    ['beef,chuck eye rst,bnls,a bf rst,ln & fat,0" fat,sel,raw', 173, 19.25, 10.67, 0, 'г', 'USDA 13791'],
    ['beef,comp of rtl cuts,ln&fat,1/8"fat,prime,ckd', 299, 26.22, 20.75, 0, 'г', 'USDA 13802'],
    ['beef,rnd,top rnd,steak,ln & fat,1/8" fat,prime,ckd,brld', 225, 31.27, 10.1, 0, 'г', 'USDA 13902'],
    ['campbell soup company,v8 splash smoothies,tropical colada', 41, 1.22, 0, 8.54, 'г', 'USDA 14088'],
    ['carbonated bev,club soda', 0, 0, 0, 0, 'г', 'USDA 14121'],
    ['coffee,inst,reg,pdr,half the caffeine', 350, 14.42, 0.5, 70.6, 'г', 'USDA 14203'],
    ['malted drk mix,nat,w/ added nutr,pdr', 372, 9.41, 1.33, 83.59, 'г', 'USDA 14309'],
    ['fruit punch juc drk,frz conc,prep w/h2o', 42, 0.07, 0.17, 10.44, 'г', 'USDA 14406'],
    ['fruit punch-flavor drk,pdr,wo/ na,prep w/h2o', 37, 0, 0.01, 9.47, 'г', 'USDA 14541'],
    ['water w/ added vitamins & minerals,swtnd, fruit flavors', 22, 0, 0, 5.49, 'г', 'USDA 14605'],
    ['bass,frsh h2o,mxd sp,raw', 114, 18.86, 3.69, 0, 'г', 'USDA 15003'],
    ['snapper,mxd sp,ckd,dry heat', 128, 26.3, 1.72, 0, 'г', 'USDA 15102'],
    ['milkfish,cooked,dry heat', 190, 26.32, 8.63, 0, 'г', 'USDA 15202'],
    ['beans,adzuki,mature seeds,cnd,swtnd', 237, 3.8, 0.03, 55.01, 'г', 'USDA 16003'],
    ['pigeon peas (red gm),mature seeds,ckd,bld,wo/salt', 121, 6.76, 0.38, 23.25, 'г', 'USDA 16102'],
    ['campbell soup company,pace,traditional refried bns', 67, 4.17, 0, 10.83, 'г', 'USDA 16202'],
    ['beans,black turtle soup,mature seeds,ckd,bld,w/salt', 130, 8.18, 0.35, 24.35, 'г', 'USDA 16317'],
    ['soybeans,mature seeds,rsted,no salt added', 471, 35.22, 25.4, 33.55, 'г', 'USDA 16410'],
    ['loma linda tender rounds w/ gravy,cnd,unprep', 145, 16.3, 5.6, 7.4, 'г', 'USDA 16504'],
    ['lamb,dom,comp of rtl cuts,ln,1/4"fat,choic,raw', 134, 20.29, 5.25, 0, 'г', 'USDA 17003'],
    ['veal,leg (top rnd),ln,ckd,pan-fried,not breaded', 183, 33.17, 4.62, 0, 'г', 'USDA 17102'],
    ['veal,var meats&by-products,liver,raw', 140, 19.93, 4.85, 2.91, 'г', 'USDA 17202'],
    ['lamb,aus,imp,frsh,leg,sirl chops,bnless,ln&fat,1/8"fat,raw', 208, 18.33, 14.38, 0, 'г', 'USDA 17302'],
    ['bagels,egg', 278, 10.6, 2.1, 53, 'г', 'USDA 18003'],
    ['cake,gingerbread,dry mix', 437, 4.4, 13.8, 74.6, 'г', 'USDA 18114'],
    ['cookies,sugar wafers w/creme filling,spl dietary', 502, 3.1, 25.7, 66, 'г', 'USDA 18202'],
    ['pie crust,standard-type,dry mix', 518, 6.9, 31.4, 52.1, 'г', 'USDA 18332'],
    ['pie crust,standard-type,prep from recipe,unbaked', 469, 5.7, 30.8, 42.3, 'г', 'USDA 18402'],
    ['kellogg\'s eggo lowfat homestyle waffles', 236, 7.06, 3.56, 44.15, 'г', 'USDA 18505'],
    ['keebler,keebler golden vanilla wafers,artificially flav', 475, 5.2, 19.5, 69.7, 'г', 'USDA 18609'],
    ['usda cmdty,bakery,flr mix low-fat', 361, 9.07, 4.7, 70.59, 'г', 'USDA 18931'],
    ['corn-based,extruded,chips,barbecue-flavor', 523, 7, 32.7, 56.2, 'г', 'USDA 19004'],
    ['candies,fudge,pnut butter,prepared-from-recipe', 387, 3.78, 6.59, 77.75, 'г', 'USDA 19102'],
    ['puddings,vanilla,dry mix,inst,prep w/ whl milk', 114, 2.7, 2.9, 19.7, 'г', 'USDA 19203'],
    ['candies,mars snackfood us,snickers almond bar', 472, 5.4, 22.4, 64.67, 'г', 'USDA 19302'],
    ['cornnuts,nacho-flavor', 438, 9.4, 14.2, 71.6, 'г', 'USDA 19402'],
    ['gelatin dssrt,dry mix,red cal,w/ asprt,added p,k,na,vit c', 345, 55.3, 0, 33.3, 'г', 'USDA 19703'],
    ['snacks,corn-base,extrud,chips,barbecue-flavor,w/enr masa flr', 523, 7, 32.7, 56.2, 'г', 'USDA 19804'],
    ['chocolate,dk,70-85% cacao sol', 598, 7.79, 42.63, 45.9, 'г', 'USDA 19904'],
    ['arrowroot flour', 357, 0.3, 0.1, 88.15, 'г', 'USDA 20003'],
    ['macaroni,protein-fortified,ckd,enr,(n x 5.70)', 164, 8.08, 0.21, 31.66, 'г', 'USDA 20102'],
    ['noodles,egg,ckd,enr,w/ salt', 138, 4.54, 2.07, 25.16, 'г', 'USDA 20310'],
    ['noodles,egg,ckd,unenr,wo/ salt', 138, 4.54, 2.07, 25.16, 'г', 'USDA 20410'],
    ['cornmeal,degermed,unenr,white', 370, 7.11, 1.75, 79.45, 'г', 'USDA 20522'],
    ['wheat flr,white (industrial),9% prot,bleached,unenr', 367, 8.89, 1.43, 77.32, 'г', 'USDA 20624'],
    ['entrees,fish fillet,battered or breaded,&fried', 232, 14.66, 12.29, 16.97, 'г', 'USDA 21047'],
    ['k fried chick,fried chick,original recipe,skn & bread', 388, 13, 29.47, 17.63, 'г', 'USDA 21424'],
    ['kashi pizza,basil pesto', 212, 12.2, 7.7, 24.2, 'г', 'USDA 21502'],
    ['morningstar farms grillers vegan,frz,unprep', 132, 16.3, 3.4, 9.1, 'г', 'USDA 22121'],
    ['beef pot pie,frz entree,prep', 220, 7.25, 11.39, 22.05, 'г', 'USDA 22529'],
    ['chili con carne w/bns,cnd entree', 107, 5.8, 3.47, 13.1, 'г', 'USDA 22904'],
    ['beef,shrt loin,prtrhs steak,ln&fat,1/8"fat,all grds,ckd,brld', 297, 23.51, 21.83, 0, 'г', 'USDA 23002'],
    ['beef,chk,und bl pot rst/stk,bnl,ln & ft,0" ft, all gr, raw', 196, 19.17, 13.26, 0, 'г', 'USDA 23102'],
    ['beef,rib eye steak/rost,bnls,lip-on,ln & fat,1/8" fat,chc,rw', 253, 18.39, 19.95, 0, 'г', 'USDA 23202'],
    ['usda commodity,bf,patties (100%),frz,ckd', 249, 22.98, 16.37, 0.91, 'г', 'USDA 23503'],
    ['beef,chuck,arm pot rst,ln,1/8" fat,all grds,ckd,brsd', 214, 34.66, 7.36, 0, 'г', 'USDA 23602'],
    ['snacks,candy rolls,yogurt-covered,fruit flav w/ hi vit c', 359, 0.46, 6.53, 74.64, 'г', 'USDA 25003'],
    ['soup,wonton,chinese restaurant', 32, 2.08, 0.26, 5.25, 'г', 'USDA 27002'],
    ['campbell soup company,v8 veg juc,organic v8', 20, 0.41, 0, 4.53, 'г', 'USDA 31005'],
    ['ascidians (tunughnak) (alaska native)', 20, 3.8, 0.5, 0, 'г', 'USDA 35004'],
    ['melon,banana (navajo)', 21, 0.84, 0.2, 4.06, 'г', 'USDA 35132'],
    ['raspberries,wild (northern plains indians)', 62, 1.12, 0.28, 13.85, 'г', 'USDA 35202'],
    ['pectin,liquid', 11, 0, 0, 2.1, 'г', 'USDA 42063'],
    ['turkey ham,sliced,ex ln,prepackaged or deli-sliced', 124, 19.6, 3.8, 2.93, 'г', 'USDA 42128'],
    ['cheese,past process,cheddar or american,fat-free', 148, 22.5, 0.8, 13.4, 'г', 'USDA 42205'],
    ['margarine-like,butter-margarine blend,80% fat,stk,wo/ salt', 718, 0.9, 80.7, 0.6, 'г', 'USDA 42307'],
    ['salad drsng,grn goddess,reg', 427, 1.9, 43.33, 7.36, 'г', 'USDA 43017'],
    ['beans,chili,barbecue,ranch style,ckd', 97, 5, 1, 16.9, 'г', 'USDA 43112'],
    ['butter replcmnt,wo/fat,pdr', 373, 2, 1, 89, 'г', 'USDA 43214'],
    ['vegetables,mxd (corn,lima bns,peas,grn bns,crrt) cnd,no salt', 37, 1.4, 0.2, 7.31, 'г', 'USDA 43312'],
    ['cheese,swiss,low sodium', 374, 28.4, 27.4, 3.4, 'г', 'USDA 43405'],
    ['cereal rte,crispy brown rice', 388, 7.1, 3.5, 86, 'г', 'USDA 43510'],
    ['cheese fd,past process,american,imitn,wo/ added vitamin d', 257, 4.08, 19.5, 16.18, 'г', 'USDA 44048'],
    ['puddings,all flavors xcpt choc,lo cal,inst,dry mix', 350, 0.81, 0.9, 84.66, 'г', 'USDA 44260'],
    ['cheese,blue', 353, 21.4, 28.74, 2.34, 'г', 'USDA 1004'],
    ['milk,choc bev,hot cocoa,homemade', 77, 3.52, 2.34, 10.74, 'г', 'USDA 1105'],
    ['cheese,parmesan,dry grated,red fat', 265, 20, 20, 1.37, 'г', 'USDA 1204'],
    ['spices,bay leaf', 313, 7.61, 8.36, 74.97, 'г', 'USDA 2004'],
    ['child formula,abbott nutr,pediasure,rtf (formerly ross)', 99, 2.86, 4.77, 11.15, 'г', 'USDA 3860'],
    ['salad drsng,kraft mayo fat free mayo drsng', 70, 0.2, 2.7, 12.4, 'г', 'USDA 4013'],
    ['salad drsng,french,home recipe', 631, 0.1, 70.2, 3.4, 'г', 'USDA 4133'],
    ['oil,safflower,salad or cooking,linoleic,(over 70%)', 884, 0, 100, 0, 'г', 'USDA 4510'],
    ['meat drippings (lard,bf tallow,mutton tallow)', 889, 0, 98.59, 0, 'г', 'USDA 4606'],
    ['salad drsng,honey mustard,reg', 464, 0.87, 40.83, 23.33, 'г', 'USDA 4703'],
    ['chicken,broilers or fryers,meat&skn&giblets&neck,rstd', 234, 26.78, 13.27, 0.06, 'г', 'USDA 5004'],
    ['chicken,broilers or fryers,wing,meat&skn,ckd,rstd', 290, 26.86, 19.46, 0, 'г', 'USDA 5103'],
    ['turkey,fryer-roasters,skn only,raw', 283, 16.6, 23.54, 0, 'г', 'USDA 5203'],
    ['poultry,mechanically deboned,from mature hens,raw', 243, 14.72, 19.98, 0, 'г', 'USDA 5303'],
    ['emu,fan fillet,raw', 103, 22.5, 0.8, 0, 'г', 'USDA 5623'],
    ['soup,bean w/ pork,cnd,cond', 129, 5.88, 4.42, 16.97, 'г', 'USDA 6004'],
    ['sauce,teriyaki,rts', 89, 5.93, 0.02, 15.56, 'г', 'USDA 6112'],
    ['soup,crm of celery,cnd,prep w/ eq volume milk', 66, 2.29, 3.91, 5.86, 'г', 'USDA 6210'],
    ['soup,healthy choic chick noodle soup,cnd', 41, 3.69, 0.63, 5.2, 'г', 'USDA 6314'],
    ['campbell\'s chunky soups,grilled sirloin steak hearty veg sp', 53, 3.27, 0.82, 7.76, 'г', 'USDA 6403'],
    ['campbell\'s red & white - microwaveable bowls,tomato soup', 44, 1.22, 0, 9.8, 'г', 'USDA 6504'],
    ['campbell soup company,pace,picante sau', 25, 0, 0, 6.25, 'г', 'USDA 6603'],
    ['soup,potato ham chowder,chunky,rts,single brand', 80, 2.7, 5.2, 5.6, 'г', 'USDA 6728'],
    ['soup,crm of chick,cnd,cond,red na', 58, 1.8, 1.3, 9.5, 'г', 'USDA 6955'],
    ['bockwurst  pork  veal  raw', 301, 14.03, 25.87, 2.95, 'г', 'USDA 7006'],
    ['oscar mayer,bologna (fat free)', 79, 12.6, 0.6, 6, 'г', 'USDA 7203'],
    ['luncheon meat,pork,ham,&chick,mincd,cnd,red na,vit c, (spam)', 293, 12.5, 25.1, 3.4, 'г', 'USDA 7906'],
    ['cereals rte,kellogg,kellogg\'s all-bran bran buds', 250, 7, 2.15, 80, 'г', 'USDA 8005'],
    ['cereals,crm of wheat,reg (10 minute),ckd w/ h2o,wo/ salt', 50, 1.44, 0.21, 10.52, 'г', 'USDA 8103'],
    ['cereals rte,malt-o-meal,coco-roos', 396, 3.7, 2.6, 89.5, 'г', 'USDA 8206'],
    ['cereals,quaker,hominy grits,yel,quick,dry', 337, 8.26, 1.66, 77.76, 'г', 'USDA 8315'],
    ['cereals,quaker,inst oatmeal,cinnamon-spice,dry', 366, 10.03, 5.46, 73.49, 'г', 'USDA 8410'],
    ['cereals rte,nature\'s path,optimum slim', 327, 16.36, 4.55, 69.09, 'г', 'USDA 8503'],
    ['cereals rte,kellogg,kellogg\'s spl k blueberry', 363, 6.8, 1.5, 86.5, 'г', 'USDA 8603'],
    ['apples,raw,without skin', 48, 0.27, 0.13, 12.76, 'г', 'USDA 9004'],
    ['fruit salad,cnd,juc pk,sol&liquids', 50, 0.51, 0.03, 13.05, 'г', 'USDA 9103'],
    ['oranges,raw,florida', 46, 0.7, 0.21, 11.54, 'г', 'USDA 9203'],
    ['raspberries,frz,red,swtnd', 103, 0.7, 0.16, 26.16, 'г', 'USDA 9306'],
    ['apricot nectar,cnd,w/ vit c', 56, 0.37, 0.09, 14.39, 'г', 'USDA 9403'],
    ['pork,frsh,comp of leg,loin,shldr,& spareribs,ln & fat,raw', 211, 18.22, 14.79, 0, 'г', 'USDA 10003'],
    ['pork,frsh,var meats&by-products,heart,raw', 118, 17.27, 4.36, 1.33, 'г', 'USDA 10103'],
    ['pork,frsh,loin,cntr rib (roasts),bnless,ln,ckd,rstd', 214, 28.81, 10.13, 0, 'г', 'USDA 10203'],
    ['usda commodity,pork,ground,fine/coarse,frz,raw', 221, 15.41, 17.18, 0, 'г', 'USDA 10805'],
    ['pork,cured,ham w/ nat juices,shank,bone-in,ln & fat,unhtd', 191, 22.35, 11.11, 0.29, 'г', 'USDA 10903'],
    ['arrowhead,raw', 99, 5.33, 0.29, 20.23, 'г', 'USDA 11005'],
    ['burdock root,ckd,bld,drnd,wo/salt', 88, 2.09, 0.14, 21.15, 'г', 'USDA 11105'],
    ['cress,garden,raw', 32, 2.6, 0.7, 5.5, 'г', 'USDA 11203'],
    ['peas,edible-podded,frz,ckd,bld,drnd,wo/salt', 52, 3.5, 0.38, 9.02, 'г', 'USDA 11303'],
    ['potatoes,french fr,all types,salt added in proc,frz,oven htd', 164, 2.66, 5.22, 27.74, 'г', 'USDA 11403'],
    ['swamp cabbage,ckd,bld,drnd,wo/salt', 20, 2.08, 0.24, 3.71, 'г', 'USDA 11504'],
    ['yambean (jicama),ckd,bld,drnd,wo/salt', 38, 0.72, 0.09, 8.82, 'г', 'USDA 11604'],
    ['artichokes,(globe or french),frz,ckd,bld,drnd,w/salt', 45, 3.11, 0.5, 9.18, 'г', 'USDA 11703'],
    ['okra,ckd,bld,drnd,w/salt', 22, 1.87, 0.21, 4.51, 'г', 'USDA 11803'],
    ['corn,swt,white,cnd,whl kernel,reg pk,sol&liquids', 64, 1.95, 0.5, 15.41, 'г', 'USDA 11903'],
    ['seeds,breadnut tree seeds,dried', 367, 8.62, 1.68, 79.39, 'г', 'USDA 12005'],
    ['coconut meat,dried (desiccated),not swtnd', 660, 6.88, 64.53, 23.65, 'г', 'USDA 12108'],
    ['chestnuts,japanese,bld&stmd', 56, 0.82, 0.19, 12.64, 'г', 'USDA 12203'],
    ['sunflower sd krnls,oil rstd,w/salt', 592, 20.06, 51.3, 22.89, 'г', 'USDA 12538'],
    ['nuts,mxd nuts,oil rstd,wo/ pnuts,w/ salt added', 615, 15.52, 56.17, 22.27, 'г', 'USDA 12638'],
    ['beef,rtl cuts,fat,raw', 674, 8.21, 70.89, 0, 'г', 'USDA 13019'],
    ['beef,rib,shortribs,ln,choic,ckd,brsd', 295, 30.76, 18.13, 0, 'г', 'USDA 13150'],
    ['beef,chuck,und bl pot rst,bnless,ln,0" fat,all grds,ckd', 216, 30.54, 10.46, 0, 'г', 'USDA 13285'],
    ['beef,var meats&by-products,brain,ckd,simmrd', 151, 11.67, 10.53, 1.48, 'г', 'USDA 13320'],
    ['beef,rnd,bttm rnd,rst,ln & fat,0" fat,sel,ckd,rstd', 175, 28.08, 6.06, 0, 'г', 'USDA 13405'],
    ['beef,shldr top blade steak,bnless,ln,0" fat,all grds,raw', 139, 20.36, 6.42, 0, 'г', 'USDA 13519'],
    ['beef,shldr top blde stk,bns,ln & fat,0" fat,choic,ckd,g', 220, 27.51, 12.26, 0, 'г', 'USDA 13650'],
    ['beef,comp of rtl cuts,ln&fat,1/8"fat,all grds,raw', 234, 18.68, 17.15, 0, 'г', 'USDA 13795'],
    ['beef,brisket,whl,ln&fat,1/8"fat,all grds,raw', 251, 18.42, 19.06, 0, 'г', 'USDA 13803'],
    ['beef,shldr top blade steak,bnless,ln & fat,0" fat,sel,raw', 137, 20.28, 6.21, 0, 'г', 'USDA 13903'],
    ['carbonated bev,crm soda', 51, 0, 0, 13.3, 'г', 'USDA 14130'],
    ['coffee&cocoa (mocha) pdr,w/whtnr&lo cal swtnr,decaffeinated', 257, 9, 13.21, 71.4, 'г', 'USDA 14204'],
    ['malted drk mix,nat,w/ added nutr,pdr,prep w/ whl milk', 86, 3.67, 3.21, 10.67, 'г', 'USDA 14310'],
    ['orange-flavor drk,brkfst type,pdr', 386, 0, 0, 98.94, 'г', 'USDA 14407'],
    ['lemonade,frz conc,pink', 192, 0.22, 0.69, 48.86, 'г', 'USDA 14542'],
    ['breakfast type drk,orange flavor,red sugar', 4, 0.04, 0, 0.9, 'г', 'USDA 14606'],
    ['bass,striped,raw', 97, 17.73, 2.33, 0, 'г', 'USDA 15004'],
    ['spot,raw', 123, 18.51, 4.9, 0, 'г', 'USDA 15103'],
    ['monkfish,cooked,dry heat', 97, 18.56, 1.95, 0, 'г', 'USDA 15203'],
    ['beans,adzuki,yokan,mature seeds', 260, 3.29, 0.12, 60.72, 'г', 'USDA 16004'],
    ['refried bns,cnd,traditional style (includes usda commodity)', 91, 5.41, 1.17, 15.26, 'г', 'USDA 16103'],
    ['campbell soup company,pace,salsa refried bns', 60, 3.33, 0, 11.67, 'г', 'USDA 16203'],
    ['beans,cranberry (roman),mature seeds,ckd,bld,w/salt', 136, 9.34, 0.46, 24.46, 'г', 'USDA 16320'],
    ['soy flr,full-fat,raw,crude prot basis (n x 6.25)', 434, 37.8, 20.65, 31.93, 'г', 'USDA 16415'],
    ['loma linda swiss stake w/ gravy,cnd,unprep', 138, 10.2, 6.2, 10.4, 'г', 'USDA 16505'],
    ['lamb,dom,comp of rtl cuts,ln,1/4"fat,choic,ckd', 206, 28.22, 9.52, 0, 'г', 'USDA 17004'],
    ['veal,leg (top rnd),ln,ckd,rstd', 150, 28.07, 3.39, 0, 'г', 'USDA 17103'],
    ['veal,var meats&by-products,liver,ckd,brsd', 192, 28.42, 6.26, 3.77, 'г', 'USDA 17203'],
    ['lamb,aus,imp,frsh,leg,sirl chps,bnless,ln&ft,1/8"ft,ckd,brld', 235, 25.75, 13.83, 0, 'г', 'USDA 17303'],
    ['bagels,cinnamon-raisin', 273, 9.8, 1.7, 55.2, 'г', 'USDA 18005'],
    ['cake,marble,dry mix,pudding-type', 416, 3.4, 11.7, 79.3, 'г', 'USDA 18117'],
    ['cookies,sugar,commly prep,spl dietary', 431, 4.1, 13, 76.8, 'г', 'USDA 18203'],
    ['pie crust,standard-type,dry mix,prep,bkd', 501, 6.7, 30.4, 50.4, 'г', 'USDA 18333'],
    ['waffles,pln,frz,ready -to-heat,tstd', 312, 7.19, 9.61, 49.29, 'г', 'USDA 18403'],
    ['kellogg\'s eggo lowfat nutri - grain waffles', 203, 6.28, 3.2, 40.27, 'г', 'USDA 18506'],
    ['krusteaz almond poppyseed muffin mix,artificially flav,dry', 418, 5.6, 10.3, 75.6, 'г', 'USDA 18610'],
    ['waffles,bttrmlk,frz,rth', 273, 6.58, 9.22, 41.05, 'г', 'USDA 18932'],
    ['corn-based,extruded,cones,pln', 510, 5.8, 26.9, 62.9, 'г', 'USDA 19005'],
    ['candies,fudge,vanilla,prepared-from-recipe', 383, 1.05, 5.45, 82.15, 'г', 'USDA 19103'],
    ['puddings,lemon,dry mix,inst,prep w/ 2% milk', 107, 2.76, 1.71, 20.2, 'г', 'USDA 19204'],
    ['marmalade,orange', 246, 0.3, 0, 66.3, 'г', 'USDA 19303'],
    ['crisped rice bar,almond', 458, 7, 20.4, 64.6, 'г', 'USDA 19403'],
    ['gelatin dssrt,dry mix,red cal,w/ asprt,no added na', 345, 55.3, 0, 33.3, 'г', 'USDA 19704'],
    ['popcorn,air-popped,white popcorn', 382, 12, 4.2, 77.9, 'г', 'USDA 19806'],
    ['candies,choc,dk,nfs (45-59% cacao sol 90%; 60-69% cacao sol', 550, 5.09, 32.2, 59.97, 'г', 'USDA 19905'],
    ['barley,hulled', 354, 12.48, 2.3, 73.48, 'г', 'USDA 20004'],
    ['macaroni,veg,dry,enr', 367, 13.14, 1.04, 74.88, 'г', 'USDA 20105'],
    ['corn flr,whole-grain,blue (harina de maiz morado)', 364, 8.75, 5.09, 73.89, 'г', 'USDA 20315'],
    ['spaghetti,dry,unenriched', 371, 13.04, 1.51, 74.67, 'г', 'USDA 20420'],
    ['spaghetti,protein-fortified,ckd,enr (n x 6.25)', 164, 8.86, 0.21, 30.88, 'г', 'USDA 20523'],
    ['wheat flr,white (industrial),10% prot,bleached,enr', 366, 9.71, 1.48, 76.22, 'г', 'USDA 20628'],
    ['tostada with guacamole', 138, 4.78, 8.91, 12.27, 'г', 'USDA 21088'],
    ['grilled chick,bacon & tomo clb sndwch,w/ chs,lettuce,& mayo', 220, 17.19, 8.05, 19.87, 'г', 'USDA 21461'],
    ['kashi pizza,mediterranean', 231, 12.7, 7.5, 31, 'г', 'USDA 21503'],
    ['morningstar farms veggie brkfst sausage patties,frz,unprep', 210, 25.8, 7.9, 8.8, 'г', 'USDA 22122'],
    ['hot pockets,croissant pockts chik,broc&chdr stufd sndwch,frz', 235, 8.9, 8.6, 30.4, 'г', 'USDA 22535'],
    ['beef stew,canned entree', 99, 4.41, 5.53, 7.85, 'г', 'USDA 22905'],
    ['beef,shrt loin,prtrhs steak,ln&fat,1/8"fat,sel,raw', 222, 20.72, 14.82, 0, 'г', 'USDA 23003'],
    ['beef,chk,und bl pot rst or stk,bnl,ln & fat,0" fat, ch, raw', 202, 19.15, 13.93, 0, 'г', 'USDA 23103'],
    ['beef,rib eye steak/rost,bnls,lip-on,ln & fat,1/8" fat,sel,rw', 230, 19.55, 16.9, 0, 'г', 'USDA 23213'],
    ['usda commodity,bf patties w/vpp,frz,raw', 225, 15.21, 16.48, 3.84, 'г', 'USDA 23506'],
    ['beef,chuck,arm pot rst,ln,1/8" fat,all grds,raw', 132, 22.11, 4.19, 0, 'г', 'USDA 23603'],
    ['form bar,mars snack us,snickersmarathonchewchocpnut bar', 396, 24.29, 13.12, 47.24, 'г', 'USDA 25004'],
    ['campbell,campbell\'s chunky soups,bf stew - full', 69, 4.08, 2.04, 8.16, 'г', 'USDA 27004'],
    ['campbell soup company,organic tomato juc', 21, 0.82, 0, 4.12, 'г', 'USDA 31006'],
    ['bear,black,meat (alaska native)', 155, 20.1, 8.3, 0, 'г', 'USDA 35007'],
    ['chilchen (red berry beverage) (navajo)', 44, 0.81, 0.63, 8.68, 'г', 'USDA 35133'],
    ['rose hips,wild (northern plains indians)', 162, 1.6, 0.34, 38.22, 'г', 'USDA 35203'],
    ['froz novlt,ice crm,van ice crm,lt,no sugar added,choc coatd', 221, 6.4, 10.1, 26.11, 'г', 'USDA 42074'],
    ['bologna,bf&pork,lofat', 230, 11.5, 19.3, 2.6, 'г', 'USDA 42129'],
    ['candies,mars snackfood us,m&m\'s almond choc candies', 522, 7.53, 27.76, 60.5, 'г', 'USDA 42227'],
    ['margarine-like,veg oil-butter sprd,red cal,tub,w/ salt', 450, 1, 50, 1, 'г', 'USDA 42309'],
    ['salad drsng,swt&sour', 15, 0.1, 0, 3.7, 'г', 'USDA 43019'],
    ['vermicelli,made from soy', 331, 0.1, 0.1, 82.32, 'г', 'USDA 43114'],
    ['salad drsng,bttrmlk,lite', 202, 1.25, 12.42, 21.33, 'г', 'USDA 43215'],
    ['pork,cured,ham,bnless,lo na,ex ln & reg,rstd', 165, 22, 7.7, 0.5, 'г', 'USDA 43325'],
    ['yeast extract spread', 185, 23.88, 0.9, 20.42, 'г', 'USDA 43406'],
    ['frozen novelties,ice type,pop,w/ lo cal swtnr', 24, 0, 0, 5.92, 'г', 'USDA 43514'],
    ['celery flakes,dried', 319, 11.3, 2.1, 63.7, 'г', 'USDA 44055'],
    ['cheese,brick', 371, 23.24, 29.68, 2.79, 'г', 'USDA 1005'],
    ['milk,goat,fluid,w/ added vitamin d', 69, 3.56, 4.14, 4.45, 'г', 'USDA 1106'],
    ['cream sub,flav,liq', 251, 0.69, 13.5, 35.07, 'г', 'USDA 1205'],
    ['caraway seed', 333, 19.77, 14.59, 49.9, 'г', 'USDA 2005'],
    ['chi formu,abbt nutr,pediasu,rtf,w/ iron & fib (former ross)', 99, 2.8, 4.7, 11.28, 'г', 'USDA 3870'],
    ['salad drsng,kraft miracle whip free nonfat drsng', 84, 0.2, 2.7, 15.5, 'г', 'USDA 4014'],
    ['salad drsng,home recipe,ckd', 157, 4.2, 9.5, 14.9, 'г', 'USDA 4134'],
    ['oil,safflower,salad or cooking,hi oleic', 884, 0, 100, 0, 'г', 'USDA 4511'],
    ['animal fat,bacon grease', 897, 0, 99.5, 0, 'г', 'USDA 4609'],
    ['salad drsng,poppyseed,creamy', 399, 0.92, 33.33, 24.53, 'г', 'USDA 4704'],
    ['chicken,broilers or fryers,meat&skn&giblets&neck,stwd', 216, 24.49, 12.37, 0.06, 'г', 'USDA 5005'],
    ['chicken,broilers or fryers,wing,meat&skn,ckd,stwd', 249, 22.78, 16.82, 0, 'г', 'USDA 5104'],
    ['turkey,fryer-roasters,skn only,ckd,rstd', 299, 20.94, 23.28, 0, 'г', 'USDA 5204'],
    ['turkey,mechanically deboned,from turkey frames,raw', 201, 13.29, 15.96, 0, 'г', 'USDA 5304'],
    ['emu,fan fillet,ckd,brld', 154, 31.27, 2.3, 0, 'г', 'USDA 5624'],
    ['soup,bean w/ frankfurters,cnd,cond', 142, 7.6, 5.31, 16.75, 'г', 'USDA 6006'],
    ['gravy,au jus,canned', 16, 1.2, 0.2, 2.5, 'г', 'USDA 6114'],
    ['soup,chs,cnd,prep w/ eq volume milk', 92, 3.77, 5.8, 6.47, 'г', 'USDA 6211'],
    ['soup,healthy choic chick & rice soup,cnd', 37, 2.53, 0.55, 5.71, 'г', 'USDA 6315'],
    ['soup,bean w/ pork,cnd,prep w/ eq volume h2o', 63, 2.88, 2.16, 8.31, 'г', 'USDA 6404'],
    ['campbell\'s red & white - microwaveable bowls,veg bf soup', 34, 2.04, 0.2, 6.12, 'г', 'USDA 6505'],
    ['campbell soup company,pace,red taco sau', 50, 0, 0, 12.5, 'г', 'USDA 6604'],
    ['soup,sirloin burger w/veg,rts,single brand', 77, 4.2, 3.7, 6.8, 'г', 'USDA 6729'],
    ['soup,tomato,cnd,cond,red na', 65, 1.61, 0.56, 13.41, 'г', 'USDA 6956'],
    ['bologna,bf', 311, 10.27, 28.19, 3.98, 'г', 'USDA 7007'],
    ['oscar mayer  bologna light (pork  chick  beef)', 202, 11.5, 14.75, 5.7, 'г', 'USDA 7205'],
    ['usda commodity,pork sausage,bulk/links/patties,frz,raw', 231, 14.95, 18.56, 0, 'г', 'USDA 7907'],
    ['cereals rte,quaker,cap\'n crunch', 398, 4.39, 5.12, 85.51, 'г', 'USDA 8010'],
    ['cereals,farina,enr,assorted brands,dry', 360, 11.6, 1.41, 73.19, 'г', 'USDA 8104'],
    ['cereals rte,quaker,quaker oat cinn life', 373, 9.01, 4.05, 79.16, 'г', 'USDA 8210'],
    ['cereals,quaker,hominy grits,white,reg,dry', 347, 8.53, 1.36, 79.16, 'г', 'USDA 8316'],
    ['cerls,qukr,inst otml,dnsr egs w/ "dnsr bns",brn sgr cinn,dry', 389, 7.67, 7.47, 75.85, 'г', 'USDA 8411'],
    ['cereals rte,ralston enr bran flakes', 310, 10.21, 3.36, 79.77, 'г', 'USDA 8504'],
    ['cereals rte,kellogg,kellogg\'s all-bran strawberry medley', 318, 10, 2.9, 79.8, 'г', 'USDA 8604'],
    ['apples,raw,wo/skn,ckd,bld', 53, 0.26, 0.36, 13.64, 'г', 'USDA 9005'],
    ['fruit salad,cnd,lt syrup,sol&liquids', 58, 0.34, 0.07, 15.14, 'г', 'USDA 9104'],
    ['oranges,raw,with peel', 63, 1.3, 0.3, 15.5, 'г', 'USDA 9205'],
    ['rhubarb,raw', 21, 0.9, 0.2, 4.54, 'г', 'USDA 9307'],
    ['grapefruit juice,pink,raw', 39, 0.5, 0.1, 9.2, 'г', 'USDA 9404'],
    ['pork,fresh,backfat,raw', 812, 2.92, 88.69, 0, 'г', 'USDA 10004'],
    ['pork,frsh,var meats&by-products,heart,ckd,brsd', 148, 23.6, 5.05, 0.4, 'г', 'USDA 10104'],
    ['pork,frsh,loin,country-style ribs,ln&fat,raw', 189, 19.34, 11.82, 0, 'г', 'USDA 10204'],
    ['hormel,cure 81 ham', 106, 18.43, 3.59, 0.21, 'г', 'USDA 10851'],
    ['pork,cured,ham w/ nat juices,rump,bone-in,ln & fat,unhtd', 200, 19.7, 13.26, 0.42, 'г', 'USDA 10904'],
    ['arrowhead,ckd,bld,drnd,wo/salt', 78, 4.49, 0.1, 16.14, 'г', 'USDA 11006'],
    ['butterbur,(fuki),raw', 14, 0.39, 0.04, 3.61, 'г', 'USDA 11106'],
    ['cress,garden,ckd,bld,drnd,wo/salt', 23, 1.9, 0.6, 3.8, 'г', 'USDA 11204'],
    ['peas,green,raw', 81, 5.42, 0.4, 14.45, 'г', 'USDA 11304'],
    ['potatoes,frz,french fr,par fr,cottage-cut,unprep', 153, 2.42, 5.78, 23.98, 'г', 'USDA 11406'],
    ['sweet potato leaves,raw', 35, 4, 0.3, 6.38, 'г', 'USDA 11505'],
    ['beets,harvard,cnd,sol&liquids', 73, 0.84, 0.06, 18.18, 'г', 'USDA 11605'],
    ['asparagus,ckd,bld,drnd,w/salt', 22, 2.4, 0.22, 4.11, 'г', 'USDA 11705'],
    ['okra,frz,ckd,bld,drnd,w/ salt', 34, 1.63, 0.24, 6.41, 'г', 'USDA 11804'],
    ['corn,swt,white,cnd,whl kernel,no salt,sol&liquids', 64, 1.95, 0.5, 15.41, 'г', 'USDA 11904'],
    ['chia seeds,dried', 486, 16.54, 30.74, 42.12, 'г', 'USDA 12006'],
    ['coconut meat,dried (desiccated),swtnd,flaked,packaged', 456, 3.13, 27.99, 51.85, 'г', 'USDA 12109'],
    ['chestnuts,japanese,rstd', 201, 2.97, 0.8, 45.13, 'г', 'USDA 12204'],
    ['sunflower sd krnls,tstd,w/salt', 619, 17.21, 56.8, 20.59, 'г', 'USDA 12539'],
    ['pecans,dry rstd,w/salt', 710, 9.5, 74.27, 13.55, 'г', 'USDA 12643'],
    ['beef,rtl cuts,fat,ckd', 680, 10.65, 70.33, 0, 'г', 'USDA 13020'],
    ['beef,rnd,full cut,ln,1/4"fat,choic,ckd,brld', 191, 29.21, 7.31, 0, 'г', 'USDA 13156'],
    ['beef,chk,und bl pot rst,bnless,ln,0" fat,all grds,ckd, brsd', 140, 21.13, 6.07, 0.31, 'г', 'USDA 13293'],
    ['beef,var meats&by-products,heart,raw', 112, 17.72, 3.94, 0.14, 'г', 'USDA 13321'],
    ['beef,rnd,bttm rnd,steak,ln,0" fat,all grds,ckd,brsd', 214, 34, 7.67, 0, 'г', 'USDA 13407'],
    ['beef,shldr top blade steak,bnless,ln,0" fat,choic,raw', 143, 20.35, 6.88, 0, 'г', 'USDA 13520'],
    ['beef,comp of rtl cuts,ln&fat,1/8"fat,all grds,ckd', 291, 26.42, 19.71, 0, 'г', 'USDA 13796'],
    ['beef,brisket,whl,ln&fat,1/8"fat,all grds,ckd,brsd', 331, 25.85, 24.5, 0, 'г', 'USDA 13804'],
    ['beef,brisket,flat half,bnless,ln & fat,0" fat,all grds,raw', 165, 20.32, 9.29, 0, 'г', 'USDA 13904'],
    ['carbonated bev,ginger ale', 34, 0, 0, 8.77, 'г', 'USDA 14136'],
    ['coffee,brewed from grounds,prep w/ tap h2o', 1, 0.12, 0.02, 0, 'г', 'USDA 14209'],
    ['malted drk mix,nat,pdr', 428, 14.29, 9.52, 71.21, 'г', 'USDA 14311'],
    ['orange-flavor drk,brkfst type,pdr,prep w/ h2o', 49, 0, 0, 12.65, 'г', 'USDA 14408'],
    ['lemonade,frz conc,pink,prep w/h2o', 43, 0.05, 0.15, 10.81, 'г', 'USDA 14543'],
    ['campbell soup company,v8 splash juc drinks,diet berry blend', 4, 0, 0, 1.23, 'г', 'USDA 14607'],
    ['bluefish,raw', 124, 20.04, 4.24, 0, 'г', 'USDA 15005'],
    ['sturgeon,mxd sp,raw', 105, 16.14, 4.04, 0, 'г', 'USDA 15104'],
    ['pike,walleye,ckd,dry heat', 119, 24.54, 1.56, 0, 'г', 'USDA 15204'],
    ['beans,baked,home prepared', 155, 5.54, 5.15, 21.63, 'г', 'USDA 16005'],
    ['bacon,meatless', 310, 10.68, 29.52, 6.32, 'г', 'USDA 16104'],
    ['campbell soup company,pace,spicy jalapeno refried bns', 63, 4.17, 0, 11.67, 'г', 'USDA 16204'],
    ['beans,french,mature seeds,ckd,bld,w/salt', 129, 7.05, 0.76, 24.02, 'г', 'USDA 16323'],
    ['soy flr,full-fat,rstd,crude prot basis (n x 6.25)', 439, 38.09, 21.86, 30.38, 'г', 'USDA 16416'],
    ['loma linda vege-burger,cnd,unprep', 114, 22.2, 1.2, 3.7, 'г', 'USDA 16506'],
    ['lamb,dom,comp of rtl cuts,fat,1/4"fat,choic,raw', 665, 6.65, 70.61, 0, 'г', 'USDA 17005'],
    ['veal,loin,ln&fat,raw', 163, 18.89, 9.14, 0, 'г', 'USDA 17104'],
    ['veal,var meats&by-products,liver,ckd,pan-fried', 193, 27.37, 6.51, 4.47, 'г', 'USDA 17204'],
    ['lamb,aus,imp,frsh,leg,sirloin chops,bnless,ln,1/8"fat,raw', 132, 20.43, 4.91, 0, 'г', 'USDA 17304'],
    ['bagels,cinnamon-raisin,tstd', 294, 10.6, 1.8, 59.3, 'г', 'USDA 18006'],
    ['cake,white,dry mix,pudding-type,enr', 423, 3.9, 9.5, 81, 'г', 'USDA 18135'],
    ['cookies,sugar,commly prep,reg (incl vanilla)', 478, 5.1, 21.1, 67.9, 'г', 'USDA 18204'],
    ['pie crust,standard-type,frz,rtb,enr', 457, 6.16, 26.07, 48.62, 'г', 'USDA 18334'],
    ['bagels,pln,enr,wo/ca prop (incl onion,poppy,sesame)', 275, 10.5, 1.6, 53.4, 'г', 'USDA 18406'],
    ['kellogg\'s eggo lowfat blueberry nutri - grain waffles', 208, 5.95, 2.83, 42.71, 'г', 'USDA 18507'],
    ['mckee baking,littl debbi nut bar,wafer w/pnut bute,choc cove', 548, 8, 32.8, 55.2, 'г', 'USDA 18612'],
    ['waffle,bttrmlk,frz,rth,tstd', 309, 7.42, 9.49, 48.39, 'г', 'USDA 18933'],
    ['corn-based,extruded,cones,nacho-flavor', 536, 6.5, 31.7, 57.3, 'г', 'USDA 19006'],
    ['candies,fudge,vanilla w/ nuts', 435, 3, 13.69, 74.61, 'г', 'USDA 19104'],
    ['egg custards,dry mix,prep w/ 2% milk', 112, 4.13, 2.83, 17.61, 'г', 'USDA 19205'],
    ['molasses', 290, 0, 0.1, 74.73, 'г', 'USDA 19304'],
    ['granola bars,soft,uncoated,choc chip', 418, 5.65, 16.57, 70.2, 'г', 'USDA 19404'],
    ['puddings,banana,dry mix,inst,w/ added oil', 386, 0, 4.4, 89, 'г', 'USDA 19705'],
    ['popcorn,oil-popped,white popcorn', 500, 9, 28.1, 57.2, 'г', 'USDA 19807'],
    ['sweeteners,for baking,brown,contains sugar & sucralose', 388, 0, 0, 97.11, 'г', 'USDA 19906'],
    ['barley,pearled,raw', 352, 9.91, 1.16, 77.72, 'г', 'USDA 20005'],
    ['macaroni,veg,ckd,enr', 128, 4.53, 0.11, 26.61, 'г', 'USDA 20106'],
    ['corn flr,whole-grain,white', 361, 6.93, 3.86, 76.85, 'г', 'USDA 20316'],
    ['spaghetti,ckd,unenr,wo/ salt', 158, 5.8, 0.93, 30.86, 'г', 'USDA 20421'],
    ['rice,white,long-grain,reg,ckd,unenr,w/salt', 130, 2.69, 0.28, 28.17, 'г', 'USDA 20545'],
    ['wheat flr,white (industrial),10% prot,bleached,unenr', 366, 9.71, 1.48, 76.22, 'г', 'USDA 20629'],
    ['crispy chick,bacon,& tomato club sndwch,w/ chs,letuce,& mayo', 257, 15.38, 11.76, 22.61, 'г', 'USDA 21462'],
    ['morningstar farms spicy black bean burger,frz,unprep', 171, 16.1, 5.7, 19.7, 'г', 'USDA 22123'],
    ['hot pockets ham \'n chs stuffed sndwch,frz', 241, 9.16, 9.14, 30.55, 'г', 'USDA 22537'],
    ['chicken pot pie,frz entree,prep', 214, 6.08, 10.83, 23.03, 'г', 'USDA 22906'],
    ['beef,shrt loin,prtrhs steak,ln&fat,1/8"fat,sel,ckd,brld', 294, 24.05, 21.18, 0, 'г', 'USDA 23004'],
    ['beef,chk,und bl pot rst/steak,bnl,ln & fat,0" fat, sel, raw', 187, 19.2, 12.27, 0, 'г', 'USDA 23104'],
    ['beef,plte stk,bnls,insd skrt,ln & fat,0" fat,all grd,ckd,grl', 245, 29.36, 14.2, 0, 'г', 'USDA 23214'],
    ['usda commodity,bf,patties (100%),frz,raw', 204, 14.63, 15.69, 0, 'г', 'USDA 23507'],
    ['beef,rnd,bttm rnd,rst,ln,1/8" fat,all grds,ckd', 163, 28, 5.72, 0, 'г', 'USDA 23604'],
    ['form bar,mars snkf us,snickers marathon multigrncrunch', 422, 18.49, 13.18, 57.27, 'г', 'USDA 25005'],
    ['campbell,campbell\'s chunky soups,bf stroganof -', 102, 4.9, 5.71, 7.35, 'г', 'USDA 27005'],
    ['campbell soup company,healthy request tomato juc', 21, 0.82, 0, 4.53, 'г', 'USDA 31007'],
    ['bear,polar,meat,raw (alaska native)', 130, 25.6, 3.1, 0, 'г', 'USDA 35008'],
    ['corn,dried (navajo)', 386, 9.88, 5.22, 74.93, 'г', 'USDA 35134'],
    ['chokecherries,raw,pitted (northern plains indians)', 162, 3.04, 1.69, 33.62, 'г', 'USDA 35204'],
    ['turkey bacon,cooked', 382, 29.6, 27.9, 3.1, 'г', 'USDA 42130'],
    ['salad drsng,coleslaw drsng,red fat', 329, 0, 20, 40, 'г', 'USDA 42230'],
    ['salad drsng,blue or roquefort chs,lo cal', 99, 5.1, 7.2, 2.9, 'г', 'USDA 43020'],
    ['beans,liq from stwd kidney bns', 47, 1.8, 3.2, 2.8, 'г', 'USDA 43125'],
    ['sweeteners,tabletop,fructose,dry,pdr', 368, 0, 0, 100, 'г', 'USDA 43216'],
    ['pork,cured,ham,lo na,ln & fat,ckd', 172, 22.3, 8.3, 0.3, 'г', 'USDA 43326'],
    ['chicken,meatless,breaded,fried', 234, 21.28, 12.77, 8.51, 'г', 'USDA 43410'],
    ['ensure plus,liq nutr', 141, 5.16, 4.52, 19.88, 'г', 'USDA 43528'],
    ['puddings,choc flavor,lo cal,inst,dry mix', 356, 5.3, 2.4, 78.2, 'г', 'USDA 44061'],
    ['cheese,brie', 334, 20.75, 27.68, 0.45, 'г', 'USDA 1006'],
    ['milk,human,mature,fluid', 70, 1.03, 4.38, 6.89, 'г', 'USDA 1107'],
    ['cream sub,flav,pdr', 498, 0.68, 21.47, 75.42, 'г', 'USDA 1206'],
    ['spices,cardamom', 311, 10.76, 6.7, 68.47, 'г', 'USDA 2006'],
    ['salad drsng,russian drsng', 355, 0.69, 26.18, 31.9, 'г', 'USDA 4015'],
    ['salad drsng,home recipe,vinegar&oil', 449, 0, 50.1, 2.5, 'г', 'USDA 4135'],
    ['vegetable oil,palm kernel', 862, 0, 100, 0, 'г', 'USDA 4513'],
    ['margarine,reg,80% fat,comp,stk,w/ salt', 717, 0.16, 80.71, 0.7, 'г', 'USDA 4610'],
    ['salad drsng,caesar,fat-free', 131, 1.47, 0.23, 30.73, 'г', 'USDA 4705'],
    ['chicken,broilers or fryers,meat & skn,raw', 215, 18.6, 15.06, 0, 'г', 'USDA 5006'],
    ['chicken,broilers or fryers,wing,meat only,raw', 126, 21.97, 3.54, 0, 'г', 'USDA 5105'],
    ['turkey,fryer-roasters,lt meat,meat&skn,raw', 133, 23.09, 3.81, 0, 'г', 'USDA 5205'],
    ['poultry food products, ground turkey, raw', 148, 19.66, 7.66, 0, 'г', 'USDA 5305'],
    ['emu,flat fillet,raw', 102, 22.25, 0.74, 0, 'г', 'USDA 5625'],
    ['soup,bean w/ ham,cnd,chunky,rts', 95, 5.19, 3.5, 11.16, 'г', 'USDA 6007'],
    ['gravy,au jus,dry', 313, 9.2, 9.63, 47.49, 'г', 'USDA 6115'],
    ['campbell soup company,red&white,25% less na chic noodl,cond', 48, 2.38, 1.59, 6.35, 'г', 'USDA 6212'],
    ['soup,healthy choic garden veg soup,cnd', 51, 2.13, 0.21, 10.04, 'г', 'USDA 6316'],
    ['campbell\'s chunky soups,healthy request chick noodle soup', 49, 3.27, 1.02, 6.94, 'г', 'USDA 6405'],
    ['campbell\'s sel gold label soups,blnded red pepp blk bean sp', 49, 1.22, 0.61, 9.39, 'г', 'USDA 6507'],
    ['campbell soup company,pace,thick & chunky salsa', 25, 0, 0, 6.25, 'г', 'USDA 6605'],
    ['soup,split pea w/ ham,chunky,red fat,red na,rts,single brand', 76, 5.2, 1.1, 11.3, 'г', 'USDA 6730'],
    ['gravy,brown inst,dry', 380, 8.53, 11.85, 59.78, 'г', 'USDA 6957'],
    ['bologna,bf & pork', 308, 15.2, 24.59, 5.49, 'г', 'USDA 7008'],
    ['oscar mayer. bologna (wisconsin made ring)', 313, 11.8, 28.4, 2.6, 'г', 'USDA 7206'],
    ['luncheon meat,pork w/ham,minced,cnd,incl spam (hormel)', 315, 13.4, 26.6, 4.6, 'г', 'USDA 7908'],
    ['cereals rte,quaker,cap\'n crunch w/ crunchberries', 397, 4.45, 4.83, 85.9, 'г', 'USDA 8011'],
    ['cereals,farina,enr,assorted brands,quick,ckd w/ h2o,wo/ salt', 55, 1.82, 0.34, 10.92, 'г', 'USDA 8105'],
    ['cereals rte,quaker,honey graham oh!s', 412, 4.01, 7.48, 83.69, 'г', 'USDA 8211'],
    ['cereals,quaker,farina,enr cinn flavor,dry', 346, 12.11, 0.79, 74.54, 'г', 'USDA 8317'],
    ['cereals,quaker,inst oatmeal express,golden brown sugar,dry', 372, 8.5, 4.78, 77.01, 'г', 'USDA 8414'],
    ['cereals rte,ralston corn biscuits', 367, 5.83, 1.05, 85.79, 'г', 'USDA 8505'],
    ['cereals rte,kashi,kashi u', 367, 10, 6.6, 76, 'г', 'USDA 8605'],
    ['apples,raw,wo/ skn,ckd,microwave', 56, 0.28, 0.42, 14.41, 'г', 'USDA 9006'],
    ['fruit salad,cnd,hvy syrup,sol&liquids', 73, 0.34, 0.07, 19.11, 'г', 'USDA 9105'],
    ['orange juice,raw', 45, 0.7, 0.2, 10.4, 'г', 'USDA 9206'],
    ['rhubarb,frozen,uncooked', 21, 0.55, 0.11, 5.1, 'г', 'USDA 9309'],
    ['peach nectar,cnd,w/ vit c', 54, 0.27, 0.02, 13.92, 'г', 'USDA 9407'],
    ['pork,frsh,belly,raw', 518, 9.34, 53.01, 0, 'г', 'USDA 10005'],
    ['pork,frsh,var meats&by-products,jowl,raw', 655, 6.38, 69.61, 0, 'г', 'USDA 10105'],
    ['pork,frsh,loin,country-style ribs,ln&fat,ckd,brsd', 273, 26.49, 17.71, 0, 'г', 'USDA 10205'],
    ['hormel always tender,pork tenderloin,teriyaki-flavored', 119, 18.2, 3.07, 4.63, 'г', 'USDA 10852'],
    ['pork,cured,ham & h2o product,whl,bnless,ln & fat,unhtd', 117, 14.05, 4.99, 4, 'г', 'USDA 10905'],
    ['artichokes,(globe or french),raw', 47, 3.27, 0.15, 10.51, 'г', 'USDA 11007'],
    ['butterbur,ckd,bld,drnd,wo/salt', 8, 0.23, 0.02, 2.16, 'г', 'USDA 11107'],
    ['cucumber,with peel,raw', 15, 0.65, 0.11, 3.63, 'г', 'USDA 11205'],
    ['peas,grn,ckd,bld,drnd,wo/salt', 84, 5.36, 0.22, 15.63, 'г', 'USDA 11305'],
    ['potatoes,frz,frch fr,par fr,cttge-cut,prep,htd oven,wo/salt', 218, 3.44, 8.2, 34.03, 'г', 'USDA 11407'],
    ['sweet potato leaves,ckd,stmd,wo/ salt', 34, 2.32, 0.3, 7.32, 'г', 'USDA 11506'],
    ['beets,pickled,cnd,sol&liquids', 65, 0.8, 0.08, 16.28, 'г', 'USDA 11609'],
    ['asparagus,cnd,no salt,sol&liquids', 15, 1.8, 0.18, 2.48, 'г', 'USDA 11707'],
    ['onions,ckd,bld,drnd,w/salt', 42, 1.36, 0.19, 9.56, 'г', 'USDA 11805'],
    ['corn,swt,white,cnd,whl kernel,drnd sol', 81, 2.62, 1, 18.59, 'г', 'USDA 11905'],
    ['cottonseed flr,part defatted (glandless)', 359, 40.96, 6.2, 40.54, 'г', 'USDA 12007'],
    ['coconut meat,dried (desiccated),swtnd,flaked,cnd', 443, 3.35, 31.69, 40.91, 'г', 'USDA 12110'],
    ['lotus seeds,raw', 89, 4.13, 0.53, 17.28, 'г', 'USDA 12205'],
    ['sunflower sd butter,w/salt', 617, 17.28, 55.2, 23.32, 'г', 'USDA 12540'],
    ['pecans,oil rstd,w/salt', 715, 9.2, 75.23, 13.01, 'г', 'USDA 12644'],
    ['beef,brisket,whl,ln,all grds,raw', 155, 20.72, 7.37, 0, 'г', 'USDA 13023'],
    ['beef,rnd,full cut,ln,1/4"fat,sel,ckd,brld', 172, 29.25, 5.22, 0, 'г', 'USDA 13158'],
    ['beef,chck,und bl pot rst or steak,bnless,ln,0" fat,choic,raw', 145, 21.19, 6.51, 0.39, 'г', 'USDA 13294'],
    ['beef,var meats&by-products,heart,ckd,simmrd', 165, 28.48, 4.73, 0.15, 'г', 'USDA 13322'],
    ['beef,rnd,bttm rnd,rst,ln,0" fat,all grds,ckd,rstd', 177, 27.76, 6.48, 0, 'г', 'USDA 13408'],
    ['beef,shldr top blade steak,bnless,ln,0" fat,sel,raw', 133, 20.39, 5.73, 0, 'г', 'USDA 13523'],
    ['beef,comp of rtl cuts,ln&fat,1/8"fat,choic,raw', 243, 18.57, 18.19, 0, 'г', 'USDA 13797'],
    ['beef,brisket,flat half,ln&fat,1/8"fat,all grds,raw', 277, 17.94, 22.18, 0, 'г', 'USDA 13805'],
    ['beef,shrt loin,prtrhs steak,ln&fat,1/8"fat,choic,raw', 258, 17.98, 20.08, 0, 'г', 'USDA 13905'],
    ['tea,rtd,nestle,cool nestea ice tea lemon flavor', 36, 0, 0, 9.09, 'г', 'USDA 14137'],
    ['coffee,brewed,espresso,rest-prep', 2, 0.12, 0.18, 0, 'г', 'USDA 14210'],
    ['malted drk mix,nat,pdr,prep w/ whl milk', 88, 3.86, 3.62, 10.23, 'г', 'USDA 14312'],
    ['orange-flavor drk,brkfst type,lo cal,pdr', 217, 3.6, 0, 85.9, 'г', 'USDA 14409'],
    ['tea,black,brewed,prep w/ distilled h2o', 1, 0, 0, 0.3, 'г', 'USDA 14544'],
    ['campbell soup company,v8 splash juc drinks,diet fruit medley', 4, 0, 0, 1.26, 'г', 'USDA 14608'],
    ['burbot,raw', 90, 19.31, 0.81, 0, 'г', 'USDA 15006'],
    ['sturgeon,mxd sp,ckd,dry heat', 135, 20.7, 5.18, 0, 'г', 'USDA 15105'],
    ['pollock,atlantic,ckd,dry heat', 118, 24.92, 1.26, 0, 'г', 'USDA 15205'],
    ['beans,bkd,cnd,pln or vegetarian', 94, 4.75, 0.37, 21.14, 'г', 'USDA 16006'],
    ['meat extender', 313, 38.11, 2.97, 38.32, 'г', 'USDA 16106'],
    ['vitasoy usa,organic nasoya ex firm tofu', 98, 10.1, 5.2, 2.6, 'г', 'USDA 16212'],
    ['beans,great northern,mature seeds,ckd,bld,w/salt', 118, 8.33, 0.45, 21.09, 'г', 'USDA 16325'],
    ['soy flr,defatted,crude prot basis (n x 6.25)', 372, 49.81, 8.9, 30.63, 'г', 'USDA 16417'],
    ['loma linda redi-burger,cnd,unprep', 146, 21.9, 2.8, 8.2, 'г', 'USDA 16507'],
    ['lamb,dom,comp of rtl cuts,fat,1/4"fat,choic,ckd', 586, 12.16, 59.18, 0, 'г', 'USDA 17006'],
    ['veal,loin,ln&fat,ckd,brsd', 284, 30.19, 17.21, 0, 'г', 'USDA 17105'],
    ['lamb,var meats&by-products,lungs,raw', 95, 16.7, 2.6, 0, 'г', 'USDA 17205'],
    ['lamb,aus,imp,frsh,leg,sirl chops,bnless,ln,1/8"fat,ckd,brld', 188, 27.63, 7.8, 0, 'г', 'USDA 17305'],
    ['bagels,oat bran', 255, 10.7, 1.2, 53.3, 'г', 'USDA 18007'],
    ['cake,white,dry mix,reg', 426, 4.5, 10.9, 78, 'г', 'USDA 18137'],
    ['cookies,sugar,refr dough', 436, 4.2, 20.7, 59, 'г', 'USDA 18205'],
    ['pie crust,standard-type,frz,rtb,enr,bkd', 508, 6.5, 28.59, 56.24, 'г', 'USDA 18335'],
    ['bagels,pln,unenr,w/ca prop (incl onion,poppy,sesame)', 275, 10.5, 1.6, 53.4, 'г', 'USDA 18407'],
    ['kellogg\'s pop-tarts pastry swirls,appl cinn danish', 413, 4.8, 17.7, 59.7, 'г', 'USDA 18508'],
    ['martha white foods,martha white\'s chewy fudge brownie mx,dry', 407, 4.42, 6.16, 83.58, 'г', 'USDA 18614'],
    ['waffle,bttrmlk,frz,rth,microwaved', 289, 6.92, 9.4, 44.16, 'г', 'USDA 18934'],
    ['snacks,corn-based,extruded,onion-flavor', 499, 7.7, 22.6, 65.1, 'г', 'USDA 19007'],
    ['candies,nestle,goobers choc covered pnuts', 512, 9.7, 34, 53, 'г', 'USDA 19105'],
    ['puddings,vanilla,dry mix,reg', 379, 0.3, 0.4, 93.5, 'г', 'USDA 19206'],
    ['candies,mars snackfood us,pop snickers bite size candies', 480, 7.15, 24.32, 61.07, 'г', 'USDA 19306'],
    ['granola bars,soft,uncoated,choc chip,graham&marshmllw', 427, 6.1, 15.5, 70.8, 'г', 'USDA 19405'],
    ['puddings,banana,dry mix,reg,w/ added oil', 387, 0, 5, 88.4, 'г', 'USDA 19706'],
    ['potato chips,pln,made w/part hydr soybn oil,salted', 536, 7, 34.6, 52.9, 'г', 'USDA 19809'],
    ['sweeteners,for baking,contains sugar & sucralose', 398, 0, 0, 99.53, 'г', 'USDA 19907'],
    ['barley,pearled,cooked', 123, 2.26, 0.44, 28.22, 'г', 'USDA 20006'],
    ['macaroni,whole-wheat,dry', 348, 14.63, 1.4, 75.03, 'г', 'USDA 20107'],
    ['corn flr,masa,enr,yel', 365, 9.28, 3.86, 76.29, 'г', 'USDA 20317'],
    ['cornmeal,degermed,unenr,yel', 370, 7.11, 1.75, 79.45, 'г', 'USDA 20422'],
    ['wheat flr,white,all-purpose,enr,unbleached', 364, 10.33, 0.98, 76.31, 'г', 'USDA 20581'],
    ['wheat flr,white (industrial),10% prot,unbleached,enr', 366, 9.71, 1.48, 76.22, 'г', 'USDA 20630'],
    ['yogurt parfait,lowfat,w/ fruit & granola', 84, 3.36, 1.01, 15.86, 'г', 'USDA 21463'],
  ];
  Set<String> favorites = {};
  static const meals = ['Завтрак', 'Обед', 'Перекус', 'Ужин'];
  String key(DateTime d) => d.toIso8601String().substring(0, 10);
  @override
  void initState() { super.initState(); load(); }
  Future<void> load() async {
    try {
      final p = await SharedPreferences.getInstance();
      final e = jsonDecode(p.getString('nutrition_v1') ?? '[]') as List;
      final supp = jsonDecode(p.getString('supplements_v1') ?? '[]') as List;
      final g = jsonDecode(p.getString('nutrition_goals_v1') ?? '[2500,180,80,260]') as List;
      if (mounted) setState(() { entries = e; recipes = jsonDecode(p.getString('recipes_v1') ?? '[]') as List; supplements = supp; goals = g; favorites = (p.getStringList('nutrition_favorites_v1') ?? []).toSet(); ready = true; error = null; });
    } catch (_) { if (mounted) setState(() => error = 'Ошибка загрузки питания'); }
  }
  Future<void> save() async {
    try {
      final p = await SharedPreferences.getInstance();
      final a = await p.setString('nutrition_v1', jsonEncode(entries));
      final b = await p.setString('nutrition_goals_v1', jsonEncode(goals));
      final c = await p.setStringList('nutrition_favorites_v1', favorites.toList());
      if (!a || !b || !c) throw StateError('save');
      if (mounted) setState(() => error = null);
    } catch (_) { if (mounted) setState(() => error = 'Ошибка сохранения'); }
  }
  double amount(dynamic e, int i) => (e['values'][i] as num).toDouble() * (e['grams'] as num).toDouble() / 100;
  Future<void> editGoals() async {
    final values = goals.map((v) => v.toString()).toList();
    final form = GlobalKey<FormState>();
    final ok = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Дневные цели КБЖУ'),
      content: SingleChildScrollView(child: Form(key: form, child: Column(mainAxisSize: MainAxisSize.min, children: [
        for (int i = 0; i < 4; i++) TextFormField(initialValue: values[i], decoration: InputDecoration(labelText: labels[i]),
          keyboardType: const TextInputType.numberWithOptions(decimal: true), onChanged: (v) => values[i] = v,
          validator: (v) { final n = double.tryParse((v ?? '').replaceAll(',', '.')); return n == null || !n.isFinite || n <= 0 ? 'Введите число больше нуля' : null; }),
      ]))),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Отмена')),
        FilledButton(onPressed: () { if (form.currentState!.validate()) Navigator.pop(ctx, true); }, child: const Text('Сохранить'))],
    ));
    if (mounted && ok == true) { setState(() => goals = values.map((v) => double.parse(v.replaceAll(',', '.'))).toList()); await save(); }
  }
  Future<void> scanBarcode(String meal) async {
    bool accepted = false;
    final code = await showDialog<String>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Сканировать штрихкод'),
      content: SizedBox(width: 420, height: 320, child: Column(children: [
        const Text('Разрешите доступ к камере и наведите её на штрихкод.'),
        const SizedBox(height: 8),
        Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(12), child: MobileScanner(
          onDetect: (capture) {
            if (accepted || !ctx.mounted) return;
            for (final barcode in capture.barcodes) {
              final value = barcode.rawValue;
              if (value != null && RegExp(r'^(\d{8}|\d{12}|\d{13}|\d{14}) async {
    String code = '';
    final picked = scanned ?? await showDialog<String>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Поиск по штрихкоду'),
      content: TextField(autofocus: true, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Цифры под штрихкодом'), onChanged: (v) => code = v.trim()),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Отмена')), FilledButton(onPressed: () => Navigator.pop(ctx,code), child: const Text('Найти'))],
    ));
    if (!mounted || picked == null) return;
    void message(String v) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(v))); }
    if (!RegExp(r'^(\d{8}|\d{12}|\d{13}|\d{14})$').hasMatch(picked)) { message('Введите корректный штрихкод'); return; }
    message('Поиск в Open Food Facts…');
    try {
      final uri = Uri.https('world.openfoodfacts.org', '/api/v2/product/$picked.json', {'fields':'product_name,product_name_ru,brands,nutriments'});
      final response = await http.get(uri).timeout(const Duration(seconds: 15));
      if (!mounted) return;
      if (response.statusCode == 404) { message('Продукт не найден. Добавьте его вручную.'); return; }
      if (response.statusCode != 200) { message('Сервис временно недоступен'); return; }
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      if (data['status'] != 1 || data['product'] is! Map) { message('Продукт не найден'); return; }
      final product = data['product'] as Map;
      final nutrients = product['nutriments'];
      final name = (product['product_name_ru'] ?? product['product_name'] ?? picked).toString();
      final brand = (product['brands'] ?? '').toString();
      final title = brand.isEmpty ? name : '$name · $brand';
      final values = <dynamic>[title];
      for (final k in ['energy-kcal_100g','proteins_100g','fat_100g','carbohydrates_100g']) {
        final v = nutrients is Map ? nutrients[k] : null;
        values.add(v is num && v.isFinite && v >= 0 ? v : '');
      }
      values.add('г');
      message('Проверьте КБЖУ и единицы по упаковке. Заполните отсутствующие значения.');
      await editFood(meal, null, values);
    } catch (_) { message('Не удалось подключиться к базе. Попробуйте позже или добавьте продукт вручную.'); }
  }
  List<double> recipeTotals(List<dynamic> ingredients) => List.generate(4, (i) => ingredients.fold<double>(0, (sum, e) => sum + (e['grams'] as num).toDouble() * (e['values'][i] as num).toDouble() / 100));
  Future<void> saveRecipes() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!await prefs.setString('recipes_v1', jsonEncode(recipes))) throw StateError('save');
    } catch (_) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Не удалось сохранить рецепты'))); }
  }
  Future<Map<String,dynamic>?> recipeIngredient(BuildContext parent, [dynamic existing]) async {
    List<dynamic>? food;
    if (existing == null) {
      String query = '';
      food = await showDialog<List<dynamic>>(context: parent, builder: (ctx) => StatefulBuilder(builder: (ctx, refresh) {
        final source = <List<dynamic>>[...foods, ...entries.reversed.map((e) => <dynamic>[e['name'], ...e['values'] as List, e['unit'] ?? 'г'])];
        final seen = <String>{};
        final visible = source.where((f) => seen.add(f[0].toString()) && query.toLowerCase().split(RegExp(r'\s+')).every((w) => f[0].toString().toLowerCase().contains(w))).toList();
        return AlertDialog(title: const Text('Ингредиент'), content: SizedBox(width: 460, height: 420, child: Column(children: [
          TextField(decoration: const InputDecoration(hintText: 'Поиск продукта'), onChanged: (v) => refresh(() => query = v)),
          Expanded(child: ListView.builder(itemCount: visible.length, itemBuilder: (ctx,i) => ListTile(title: Text(visible[i][0].toString()), onTap: () => Navigator.pop(ctx,visible[i])))),
        ])), actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Отмена')), TextButton(onPressed: () => Navigator.pop(ctx,<dynamic>[]), child: const Text('Свой ингредиент'))]);
      }));
      if (food == null || !parent.mounted) return null;
    }
    String name = existing?['name']?.toString() ?? (food!.isEmpty ? '' : food[0].toString());
    final values = List<String>.generate(5, (i) => i == 0 ? (existing?['grams']?.toString() ?? '100') : (existing != null ? existing['values'][i-1].toString() : food!.isEmpty ? '' : food[i].toString()));
    String unit = existing?['unit']?.toString() ?? (food != null && food.length > 5 ? food[5].toString() : 'г');
    final form = GlobalKey<FormState>();
    final ok = await showDialog<bool>(context: parent, builder: (ctx) => StatefulBuilder(builder: (ctx, refresh) => AlertDialog(title: const Text('Количество ингредиента'), content: SingleChildScrollView(child: Form(key: form, child: Column(mainAxisSize: MainAxisSize.min, children: [
      TextFormField(initialValue: name, decoration: const InputDecoration(labelText: 'Название'), onChanged: (v) => name = v, validator: (v) => (v ?? '').trim().isEmpty ? 'Введите название' : null),
      DropdownButton<String>(value: unit, items: const [DropdownMenuItem(value:'г',child:Text('Граммы')),DropdownMenuItem(value:'мл',child:Text('Миллилитры'))], onChanged: (v) { if(v != null) refresh(() => unit = v); }),
      Text('КБЖУ на 100 $unit — проверьте по упаковке'),
      for(int i=0;i<5;i++) TextFormField(initialValue: values[i], decoration: InputDecoration(labelText: i==0 ? 'Количество, $unit' : labels[i-1]), keyboardType: const TextInputType.numberWithOptions(decimal:true), onChanged:(v)=>values[i]=v, validator:(v){final n=double.tryParse((v??'').replaceAll(',','.'));return n==null || !n.isFinite || n<0 || (i==0 && n==0) ? 'Введите корректное число' : null;}),
    ]))), actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Отмена')),FilledButton(onPressed:(){if(form.currentState!.validate()) Navigator.pop(ctx,true);},child:const Text('Добавить'))])));
    if(ok!=true) return null;
    final nums=values.map((v)=>double.parse(v.replaceAll(',','.'))).toList();
    return {'name':name.trim(),'grams':nums.first,'unit':unit,'values':nums.sublist(1)};
  }
  Future<void> editRecipe([dynamic existing]) async {
    String name=existing?['name']?.toString() ?? '';
    String weight=existing?['weight']?.toString() ?? '';
    final ingredients=<dynamic>[...?existing?['ingredients'] as List?];
    final form=GlobalKey<FormState>();
    final ok=await showDialog<bool>(context:context,builder:(ctx)=>StatefulBuilder(builder:(ctx,refresh){
      final totals=recipeTotals(ingredients);
      final w=double.tryParse(weight.replaceAll(',','.'));
      return AlertDialog(title:const Text('Мой рецепт'),content:SizedBox(width:460,child:SingleChildScrollView(child:Form(key:form,child:Column(mainAxisSize:MainAxisSize.min,children:[
        TextFormField(initialValue:name,decoration:const InputDecoration(labelText:'Название блюда'),onChanged:(v)=>name=v,validator:(v)=>(v??'').trim().isEmpty?'Введите название':null),
        for(int i=0;i<ingredients.length;i++) ListTile(title:Text(ingredients[i]['name'].toString()),subtitle:Text("${ingredients[i]['grams']} ${ingredients[i]['unit']}"),onTap:()async{final e=await recipeIngredient(ctx,ingredients[i]);if(e!=null&&ctx.mounted)refresh(()=>ingredients[i]=e);},trailing:IconButton(icon:const Icon(Icons.delete_outline),onPressed:()=>refresh(()=>ingredients.removeAt(i)))),
        OutlinedButton.icon(onPressed:()async{final e=await recipeIngredient(ctx);if(e!=null&&ctx.mounted)refresh(()=>ingredients.add(e));},icon:const Icon(Icons.add),label:const Text('Добавить ингредиент')),
        TextFormField(initialValue:weight,decoration:const InputDecoration(labelText:'Вес готового блюда, г'),keyboardType:const TextInputType.numberWithOptions(decimal:true),onChanged:(v)=>refresh(()=>weight=v),validator:(v){final n=double.tryParse((v??'').replaceAll(',','.'));return n==null||!n.isFinite||n<=0?'Введите вес больше нуля':null;}),
        const SizedBox(height:12),const Text('КБЖУ всего блюда'),
        for(int i=0;i<4;i++) Text('${labels[i]}: ${totals[i].toStringAsFixed(1)}'),
        if(w!=null&&w.isFinite&&w>0) ...[const Text('На 100 г готового блюда'),for(int i=0;i<4;i++) Text('${labels[i]}: ${(totals[i]*100/w).toStringAsFixed(1)}')],
      ])))),actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Отмена')),FilledButton(onPressed:ingredients.isEmpty?null:(){if(form.currentState!.validate())Navigator.pop(ctx,true);},child:const Text('Сохранить'))]);
    }));
    if(!mounted||ok!=true)return;
    final item={'name':name.trim(),'weight':double.parse(weight.replaceAll(',','.')),'ingredients':ingredients};
    setState((){if(existing==null){recipes.add(item);}else{recipes[recipes.indexOf(existing)]=item;}});
    await saveRecipes();
  }
  Future<void> myRecipes([String? meal]) async {
    final selected=await showDialog<dynamic>(context:context,builder:(ctx)=>AlertDialog(title:const Text('Мои рецепты'),content:SizedBox(width:460,child:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[
      if(recipes.isEmpty)const Text('Пока нет рецептов'),
      for(final r in recipes) ListTile(title:Text(r['name'].toString()),subtitle:Text("${r['weight']} г · ${recipeTotals(r['ingredients'] as List)[0].toStringAsFixed(1)} ккал всего"),onTap:()=>Navigator.pop(ctx,{'action':meal==null?'edit':'use','recipe':r}),trailing:PopupMenuButton<String>(onSelected:(v)=>Navigator.pop(ctx,{'action':v,'recipe':r}),itemBuilder:(_)=>const [PopupMenuItem(value:'edit',child:Text('Редактировать')),PopupMenuItem(value:'delete',child:Text('Удалить'))])),
    ]))),actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Закрыть')),FilledButton(onPressed:()=>Navigator.pop(ctx,{'action':'new'}),child:const Text('Создать рецепт'))]));
    if(!mounted||selected==null)return;
    final r=selected['recipe'];
    switch(selected['action']){
      case 'new': await editRecipe(); break;
      case 'edit': await editRecipe(r); break;
      case 'delete':
        final yes=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:const Text('Удалить рецепт?'),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Отмена')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Удалить'))]));
        if(mounted&&yes==true){setState(()=>recipes.remove(r));await saveRecipes();} break;
      case 'use':
        if(meal!=null)await editFood(meal,null,<dynamic>[r['name'],...recipeTotals(r['ingredients'] as List).map((v)=>v*100/(r['weight'] as num)), 'г']); break;
    }
  }
  Future<void> chooseFood(String meal) async {
    String query = '';
    int mode = 0;
    final recent = <List<dynamic>>[];
    final seen = <String>{};
    for (final e in entries.reversed) {
      final name = e['name'] as String;
      if (seen.add(name)) recent.add([name, ...e['values'] as List]);
    }
    final all = <List<dynamic>>[...foods, ...recent.where((r) => !foods.any((f) => f[0] == r[0]))];
    final picked = await showDialog<List<dynamic>>(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx, refresh) {
      final source = mode == 2 ? recent : mode == 1 ? all.where((f) => favorites.contains(f[0])) : all;
      final words = query.toLowerCase().replaceAll('ё','е').trim().split(RegExp(r'\s+'));
      final visible = source.where((f) => words.every((w) => f[0].toString().toLowerCase().replaceAll('ё','е').contains(w))).toList();
      visible.sort((a,b) => a[0].toString().compareTo(b[0].toString()));
      return AlertDialog(title: const Text('Каталог продуктов'),
        content: SizedBox(width: 480, height: 420, child: Column(children: [
          TextField(autofocus: true, decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Поиск продукта'), onChanged: (v) => refresh(() => query = v)),
          Wrap(spacing: 6, children: [
            for (int i = 0; i < 3; i++) ChoiceChip(label: Text(['Все','Избранное','Недавние'][i]), selected: mode == i, onSelected: (_) => refresh(() => mode = i)),
          ]),
          const Text('1000 продуктов · русские и английские названия. USDA: значения на 100 г; сверяйте этикетку.', style: TextStyle(color: Colors.white60)),
          Expanded(child: ListView(children: [
            if (visible.isEmpty) const Text('Продукты не найдены'),
            for (final f in visible) ListTile(title: Text(f[0] as String),
              subtitle: Text('${f[1]} ккал · Б ${f[2]} · Ж ${f[3]} · У ${f[4]}${f.length > 6 ? " · ${f[6]}" : ""}'),
              onTap: () => Navigator.pop(ctx, f),
              trailing: IconButton(icon: Icon(favorites.contains(f[0]) ? Icons.star : Icons.star_border, color: _orange), onPressed: () {
                refresh(() { if (!favorites.add(f[0] as String)) favorites.remove(f[0]); });
                save();
              })),
          ])),
        ])),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Отмена')), TextButton(onPressed: () => Navigator.pop(ctx, <dynamic>['__recipe__']), child: const Text('Рецепты')), TextButton(onPressed: () => Navigator.pop(ctx, <dynamic>['__scan__']), child: const Text('Сканировать')), TextButton(onPressed: () => Navigator.pop(ctx, <dynamic>['__barcode__']), child: const Text('Штрихкод')), TextButton(onPressed: () => Navigator.pop(ctx, <dynamic>[]), child: const Text('Свой продукт'))]);
    }));
    if (!mounted || picked == null) return;
    if (picked.isEmpty) { await editFood(meal); return; }
    if (picked.length == 1 && picked[0] == '__recipe__') { await myRecipes(meal); return; }
    if (picked.length == 1 && picked[0] == '__scan__') { await scanBarcode(meal); return; }
    if (picked.length == 1 && picked[0] == '__barcode__') { await lookupBarcode(meal); return; }
    await editFood(meal, null, picked);
  }
  bool isDrink(String name) => RegExp(r'вода|сок|молоко|кефир|ряженка|сливки|кофе|чай|напиток|лимонад|компот|морс|квас', caseSensitive: false).hasMatch(name);
  String portionValue(String amount, String nutrient) {
    final a = double.tryParse(amount.replaceAll(',', '.'));
    final n = double.tryParse(nutrient.replaceAll(',', '.'));
    if (a == null || n == null || !a.isFinite || !n.isFinite || a < 0 || n < 0) return '—';
    final total = a * n / 100;
    return total.isFinite ? total.toStringAsFixed(1) : '—';
  }
  Future<void> editFood(String meal, [dynamic existing, List<dynamic>? preset]) async {
    String name = existing?['name']?.toString() ?? preset?[0]?.toString() ?? '';
    final values = <String>[existing?['grams']?.toString() ?? '100', for (int i = 0; i < 4; i++) existing == null ? (preset == null ? '' : preset[i+1].toString()) : existing['values'][i].toString()];
    String unit = existing?['unit']?.toString() ?? (preset != null && preset.length > 5 ? preset[5].toString() : (isDrink(name) ? 'мл' : 'г'));
    final form = GlobalKey<FormState>();
    final ok = await showDialog<bool>(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx, refresh) => AlertDialog(
      title: Text(existing == null ? 'Добавить продукт' : 'Изменить продукт'),
      content: SizedBox(width: 420, child: SingleChildScrollView(child: Form(key: form, child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextFormField(initialValue: name, decoration: const InputDecoration(labelText: 'Название продукта'), onChanged: (v) => name = v, validator: (v) => (v ?? '').trim().isEmpty ? 'Введите название' : null),
        DropdownButton<String>(value: unit, items: const [DropdownMenuItem(value: 'г', child: Text('Граммы')), DropdownMenuItem(value: 'мл', child: Text('Миллилитры'))], onChanged: (v) { if (v != null) refresh(() => unit = v); }),
        Text('Укажите КБЖУ на 100 $unit с упаковки продукта.'),
        for (int i = 0; i < 5; i++) TextFormField(initialValue: values[i], decoration: InputDecoration(labelText: i == 0 ? 'Порция, $unit' : labels[i-1]),
          keyboardType: const TextInputType.numberWithOptions(decimal: true), onChanged: (v) => refresh(() => values[i] = v),
          validator: (v) { final n = double.tryParse((v ?? '').replaceAll(',', '.')); return n == null || !n.isFinite || n < 0 || (i == 0 && n == 0) ? 'Введите корректное число' : null; }),
        const SizedBox(height: 16),
        Text('КБЖУ на порцию: ${values[0]} $unit', style: const TextStyle(fontWeight: FontWeight.bold)),
        for (int i = 1; i < 5; i++)
          Text('${labels[i-1]}: ${portionValue(values[0], values[i])} ${i == 1 ? 'ккал' : 'г'}'),
      ])))),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Отмена')),
        FilledButton(onPressed: () { if (form.currentState!.validate()) Navigator.pop(ctx, true); }, child: const Text('Сохранить'))],
    )));
    if (!mounted || ok != true) return;
    final nums = values.map((v) => double.parse(v.replaceAll(',', '.'))).toList();
    final item = {'name': name.trim(), 'date': key(day), 'meal': meal, 'grams': nums.first, 'unit': unit, 'values': nums.sublist(1)};
    setState(() { if (existing == null) { entries.add(item); } else { entries[entries.indexOf(existing)] = item; } });
    await save();
  }
  @override
  Widget build(BuildContext context) {
    if (!ready) return error == null ? const Center(child: CircularProgressIndicator()) : TextButton(onPressed: load, child: Text(error!));
    final daily = entries.where((e) => e['date'] == key(day)).toList();
    final suppDaily = supplements.where((e) => e['date'] == key(day) && e['macros'] is List).toList();
    final totals = List.generate(4, (i) => daily.fold<double>(0, (sum, e) => sum + amount(e, i)) + suppDaily.fold<double>(0, (sum,e) => sum + (e['macros'][i] as num).toDouble()));
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(widget.summaryOnly ? 'Питание сегодня' : 'Питание', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
      if (!widget.summaryOnly) Wrap(spacing: 8, children: [
        OutlinedButton.icon(icon: const Icon(Icons.calendar_today), label: Text(key(day)), onPressed: () async {
          final picked = await showDatePicker(context: context, initialDate: day, firstDate: DateTime(2000), lastDate: DateTime(2100));
          if (mounted && picked != null) setState(() => day = picked);
        }),
        TextButton(onPressed: editGoals, child: const Text('Цели КБЖУ')),
        OutlinedButton.icon(onPressed: () => myRecipes(), icon: const Icon(Icons.menu_book), label: const Text('Мои рецепты')),
      ]),
      Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        for (int i = 0; i < 4; i++) ...[
          Text('${labels[i]}: ${totals[i].toStringAsFixed(1)} / ${goals[i]}'),
          const SizedBox(height: 6),
          LinearProgressIndicator(value: (totals[i] / (goals[i] as num)).clamp(0.0, 1.0).toDouble(), color: [_orange, _orange, Colors.amber, Colors.lightBlue][i]),
          const SizedBox(height: 12),
        ],
      ]))),
      if (error != null) TextButton(onPressed: save, child: Text(error!)),
      if (!widget.summaryOnly) const WaterDiary(),
      if (!widget.summaryOnly && suppDaily.isNotEmpty) Card(child: Padding(padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Спортивные добавки · учтены автоматически', style: TextStyle(fontWeight: FontWeight.bold)),
        for (final e in suppDaily) ListTile(title: Text(e['name'].toString()), subtitle: Text("${e['macros'][0]} ккал · Б ${e['macros'][1]} · Ж ${e['macros'][2]} · У ${e['macros'][3]} г")),
        const Text('Редактирование и удаление — в разделе Добавки.'),
      ]))),
      if (!widget.summaryOnly) for (final meal in meals) Card(child: Padding(padding: const EdgeInsets.all(12), child: Column(children: [
        Row(children: [Expanded(child: Text(meal, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))), IconButton(onPressed: () => chooseFood(meal), icon: const Icon(Icons.add_circle_outline), tooltip: 'Добавить продукт')]),
        for (final e in daily.where((e) => e['meal'] == meal)) ListTile(
          title: Text(e['name'] as String),
          subtitle: Text('${e['grams']} ${e['unit'] ?? 'г'} · ${amount(e, 0).toStringAsFixed(1)} ккал'),
          onTap: () => editFood(meal, e),
          trailing: IconButton(icon: const Icon(Icons.delete_outline), onPressed: () async {
            final yes = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(title: const Text('Удалить продукт?'), actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Отмена')), FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Удалить'))]));
            if (mounted && yes == true) { setState(() => entries.remove(e)); await save(); }
          }),
        ),
      ]))),
    ]);
  }
}

class NutritionProfile extends StatefulWidget {
  const NutritionProfile({super.key});
  @override
  State<NutritionProfile> createState() => _NutritionProfileState();
}
class _NutritionProfileState extends State<NutritionProfile> {
  final form = GlobalKey<FormState>();
  final fields = List.generate(4, (_) => TextEditingController());
  final labels = ['Возраст, лет', 'Рост, см', 'Текущий вес, кг', 'Желаемый вес, кг'];
  int sex = 0, activity = 1, goal = 1;
  bool ready = false;
  List<double>? result;
  String? error;
  @override
  void initState() { super.initState(); load(); }
  Future<void> load() async {
    try {
      final p = await SharedPreferences.getInstance();
      final data = jsonDecode(p.getString('nutrition_profile_v1') ?? '{}') as Map;
      if (!mounted) return;
      setState(() {
        for (int i = 0; i < 4; i++) { fields[i].text = (data['fields'] as List?)?[i]?.toString() ?? ''; }
        sex = data['sex'] as int? ?? 0;
        activity = data['activity'] as int? ?? 1;
        goal = data['goal'] as int? ?? 1;
        ready = true;
      });
    } catch (_) { if (mounted) setState(() => error = 'Ошибка загрузки профиля'); }
  }
  @override
  void dispose() { for (final c in fields) { c.dispose(); } super.dispose(); }
  double number(int i) => double.parse(fields[i].text.replaceAll(',', '.'));
  void calculate() {
    if (!form.currentState!.validate()) return;
    final age = number(0), height = number(1), weight = number(2);
    final bmr = 10 * weight + 6.25 * height - 5 * age + (sex == 0 ? 5 : -161);
    final maintenance = bmr * [1.2, 1.375, 1.55, 1.725, 1.9][activity];
    final kcal = (maintenance * [0.9, 1.0, 1.1][goal]).roundToDouble();
    final protein = weight * 1.6;
    final fat = kcal * 0.30 / 9;
    final carbs = (kcal - protein * 4 - fat * 9) / 4;
    if (carbs <= 0 || kcal < 1200) {
      setState(() { result = null; error = 'Для этих параметров нужна индивидуальная оценка специалиста.'; }); return;
    }
    setState(() { result = [kcal, protein.roundToDouble(), fat.roundToDouble(), carbs.roundToDouble()]; error = null; });
  }
  Future<void> save({bool apply = false}) async {
    if (!form.currentState!.validate()) return;
    if (apply && result == null) return;
    try {
      final p = await SharedPreferences.getInstance();
      final ok = await p.setString('nutrition_profile_v1', jsonEncode({'fields': fields.map((c) => c.text).toList(), 'sex': sex, 'activity': activity, 'goal': goal}));
      if (!ok) throw StateError('save');
      if (apply && !await p.setString('nutrition_goals_v1', jsonEncode(result))) throw StateError('save');
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(apply ? 'Цели перенесены в дневник питания' : 'Профиль сохранён')));
    } catch (_) { if (mounted) setState(() => error = 'Ошибка сохранения'); }
  }
  Widget choice(String label, int value, List<String> options, ValueChanged<int> update) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(label),
    DropdownButton<int>(isExpanded: true, value: value, items: [for (int i = 0; i < options.length; i++) DropdownMenuItem(value: i, child: Text(options[i]))], onChanged: (v) { if (v != null) setState(() { update(v); result = null; }); }),
  ]);
  @override
  Widget build(BuildContext context) {
    if (!ready) return error == null ? const CircularProgressIndicator() : TextButton(onPressed: load, child: Text(error!));
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Профиль', style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold)),
      const Text('Персональный расчёт КБЖУ · для взрослых'),
      Card(child: Padding(padding: const EdgeInsets.all(16), child: Form(key: form, child: Column(children: [
        choice('Пол для формулы', sex, ['Мужской','Женский'], (v) => sex = v),
        for (int i = 0; i < 4; i++) TextFormField(controller: fields[i], decoration: InputDecoration(labelText: labels[i]), keyboardType: const TextInputType.numberWithOptions(decimal: true), onChanged: (_) => setState(() => result = null), validator: (v) {
          final n = double.tryParse((v ?? '').replaceAll(',', '.'));
          final min = [18, 100, 30, 30][i], max = [100, 250, 350, 350][i];
          return n == null || !n.isFinite || n < min || n > max ? 'Допустимый диапазон: $min–$max' : null;
        }),
        const SizedBox(height: 12),
        choice('Активность', activity, ['Минимальная','Лёгкая','Средняя','Высокая','Очень высокая'], (v) => activity = v),
        choice('Цель', goal, ['Снижение веса','Поддержание веса','Набор массы'], (v) => goal = v),
        Wrap(spacing: 8, children: [FilledButton(onPressed: calculate, child: const Text('Рассчитать')), OutlinedButton(onPressed: () => save(), child: const Text('Сохранить профиль'))]),
      ])))),
      if (error != null) Text(error!, style: const TextStyle(color: Colors.redAccent)),
      if (result != null) Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Ориентировочная дневная норма', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        for (int i = 0; i < 4; i++) Text('${['Калории','Белки','Жиры','Углеводы'][i]}: ${result![i].toStringAsFixed(0)} ${i == 0 ? 'ккал' : 'г'}'),
        FilledButton(onPressed: () => save(apply: true), child: const Text('Применить в питании')),
      ]))),
      const Text('Расчёт по Миффлину — Сан Жеору. Цель меняет калории на 10%. Желаемый вес сохраняется как ориентир и не входит в формулу. Не предназначено для беременности, кормления грудью или лечебного питания. При медицинских ограничениях согласуйте цели со специалистом.'),
    ]);
  }
}

class WaterDiary extends StatefulWidget {
  const WaterDiary({super.key});
  @override
  State<WaterDiary> createState() => _WaterDiaryState();
}
class _WaterDiaryState extends State<WaterDiary> {
  Map<String,dynamic> days = {};
  int target = 0;
  int? custom;
  bool ready = false;
  String? error;
  String get today => DateTime.now().toIso8601String().substring(0,10);
  @override
  void initState() { super.initState(); load(); }
  Future<void> load() async {
    try {
      final p = await SharedPreferences.getInstance();
      final profile = jsonDecode(p.getString('nutrition_profile_v1') ?? '{}') as Map;
      final fields = profile['fields'] as List?;
      final weight = fields == null ? null : double.tryParse(fields[2].toString().replaceAll(',', '.'));
      final data = jsonDecode(p.getString('water_days_v1') ?? '{}') as Map<String,dynamic>;
      if (mounted) setState(() { days = data; custom = p.getInt('water_goal_v1'); target = weight != null && weight.isFinite && weight > 0 ? (weight * 30).round() : 0; ready = true; error = null; });
    } catch (_) { if (mounted) setState(() => error = 'Ошибка загрузки воды'); }
  }
  Future<void> save() async {
    try {
      final p = await SharedPreferences.getInstance();
      final ok = await p.setString('water_days_v1', jsonEncode(days));
      final ok2 = custom == null ? await p.remove('water_goal_v1') : await p.setInt('water_goal_v1', custom!);
      if (!ok || !ok2) throw StateError('save');
      if (mounted) setState(() => error = null);
    } catch (_) { if (mounted) setState(() => error = 'Ошибка сохранения воды'); }
  }
  void add(int ml) {
    setState(() => days[today] = ((days[today] as num? ?? 0).toInt() + ml).clamp(0, 100000));
    save();
  }
  Future<void> input(bool goal) async {
    String value = '';
    final form = GlobalKey<FormState>();
    final n = await showDialog<int>(context: context, builder: (ctx) => AlertDialog(
      title: Text(goal ? 'Дневная цель воды' : 'Количество воды'),
      content: Form(key: form, child: TextFormField(autofocus: true, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Миллилитры'), onChanged: (v) => value = v, validator: (v) { final n = int.tryParse(v ?? ''); return n == null || n <= 0 || n > 20000 ? 'Введите число от 1 до 20000' : null; })),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Отмена')), FilledButton(onPressed: () { if (form.currentState!.validate()) Navigator.pop(ctx, int.parse(value)); }, child: const Text('Сохранить'))],
    ));
    if (!mounted || n == null) return;
    if (goal) { setState(() => custom = n); await save(); } else { add(n); }
  }
  @override
  Widget build(BuildContext context) {
    if (!ready) return error == null ? const CircularProgressIndicator() : TextButton(onPressed: load, child: Text(error!));
    final ml = (days[today] as num? ?? 0).toInt();
    final goal = custom ?? target;
    return Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Питьевая вода', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
      Text('$ml / ${goal > 0 ? goal.toString() : "—"} мл'),
      LinearProgressIndicator(value: goal > 0 ? (ml / goal).clamp(0.0, 1.0).toDouble() : 0, color: Colors.lightBlue),
      Text(goal == 0 ? 'Укажите вес в профиле или задайте цель вручную.' : 'Ориентир: 30 мл/кг. Это не обязательная норма; учитывайте другие жидкости, активность и ограничения врача.'),
      Wrap(spacing: 8, children: [
        for (final n in [150,250,500]) OutlinedButton(onPressed: () => add(n), child: Text('+$n мл')),
        TextButton(onPressed: () => input(false), child: const Text('Свой объём')),
        TextButton(onPressed: () => add(-250), child: const Text('−250 мл')),
        TextButton(onPressed: () => input(true), child: const Text('Изменить цель')),
        if (custom != null) TextButton(onPressed: () { setState(() => custom = null); save(); }, child: const Text('Автоцель')),
      ]),
      if (error != null) TextButton(onPressed: save, child: Text(error!)),
    ])));
  }
}

class SupplementDiary extends StatefulWidget {
  const SupplementDiary({super.key});
  @override
  State<SupplementDiary> createState() => _SupplementDiaryState();
}
class _SupplementDiaryState extends State<SupplementDiary> {
  static const catalog = <String,List<String>>{
'Протеин и питание': ['Сывороточный концентрат','Сывороточный изолят','Сывороточный гидролизат','Казеин','Молочный протеин','Яичный протеин','Соевый протеин','Гороховый протеин','Рисовый протеин','Конопляный протеин','Растительный протеиновый комплекс','Гейнер','Протеиновый батончик','Коллагеновые пептиды'],
'Аминокислоты': ['BCAA','EAA','Лейцин','Изолейцин','Валин','Глютамин','Аргинин','Цитруллин','Цитруллин малат','Бета-аланин','Таурин','Глицин','Тирозин','Лизин','Триптофан','Карнитин'],
'Креатин': ['Креатин моногидрат','Креатин гидрохлорид','Креатин цитрат','Креатин малат','Буферизованный креатин'],
'Витамины': ['Витамин A','Витамин B1','Витамин B2','Витамин B3','Витамин B5','Витамин B6','Витамин B7','Витамин B9','Витамин B12','Витамин C','Витамин D2','Витамин D3','Витамин E','Витамин K1','Витамин K2','B-комплекс','Мультивитамины'],
'Минералы и электролиты': ['Магний','Магний цитрат','Магний глицинат','Кальций','Цинк','Железо','Селен','Йод','Медь','Марганец','Хром','Молибден','Калий','Натрий','Фосфор','Электролитный комплекс'],
'Жирные кислоты': ['Омега-3','EPA','DHA','Рыбий жир','Масло водорослей','Омега-6','Омега-9','Льняное масло','MCT масло'],
'Выносливость и энергия': ['Изотоник','Углеводный гель','Мальтодекстрин','Декстроза','Циклический декстрин','Предтренировочный комплекс','Кофеин','Свекольный концентрат'],
'Другие добавки': ['Коэнзим Q10','Глюкозамин','Хондроитин','MSM','Пробиотики','Пребиотики','Псиллиум','Пищеварительные ферменты','Лецитин','Холин','Инозитол','Лактаза'],
  };
  List<dynamic> entries = [];
  List<String> own = [];
  Map<String,dynamic> presets = {};
  String presetKey(String name) => name.trim().toLowerCase();
  DateTime day = DateTime.now();
  bool ready = false;
  String? error;
  String key(DateTime d) => d.toIso8601String().substring(0,10);
  @override
  void initState() { super.initState(); load(); }
  Future<void> load() async {
    try {
      final p = await SharedPreferences.getInstance();
      final data = jsonDecode(p.getString('supplements_v1') ?? '[]') as List;
      if (mounted) setState(() { entries = data; presets = jsonDecode(p.getString('supplement_presets_v1') ?? '{}') as Map<String,dynamic>; own = p.getStringList('supplement_custom_v1') ?? []; ready = true; error = null; });
    } catch (_) { if (mounted) setState(() => error = 'Ошибка загрузки'); }
  }
  Future<void> save() async {
    try {
      final p = await SharedPreferences.getInstance();
      if (!await p.setString('supplements_v1', jsonEncode(entries))) throw StateError('save');
      if (!await p.setString('supplement_presets_v1', jsonEncode(presets))) throw StateError('save');
      if (!await p.setStringList('supplement_custom_v1', own)) throw StateError('save');
      if (mounted) setState(() => error = null);
    } catch (_) { if (mounted) setState(() => error = 'Ошибка сохранения'); }
  }
  Future<void> choose() async {
    String q = '';
    final name = await showDialog<String>(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx, refresh) => AlertDialog(
      title: const Text('Каталог добавок'),
      content: SizedBox(width: 440, child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(decoration: const InputDecoration(labelText: 'Поиск', prefixIcon: Icon(Icons.search)), onChanged: (v) => refresh(() => q = v.toLowerCase().trim())),
        for (final g in {...catalog, 'Мои добавки': own}.entries)
          if (g.value.any((v) => v.toLowerCase().contains(q))) ExpansionTile(key: ValueKey(g.key + (q.isEmpty ? 'all' : 'search')), initiallyExpanded: q.isNotEmpty, title: Text(g.key), children: [
            for (final n in g.value.where((v) => v.toLowerCase().contains(q))) ListTile(title: Text(n), onTap: () => Navigator.pop(ctx,n)),
          ]),
      ]))),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Отмена')), FilledButton(onPressed: () => Navigator.pop(ctx,''), child: const Text('Своя добавка'))],
    )));
    if (mounted && name != null) await edit(name: name);
  }
  Future<void> edit({String name = '', dynamic existing}) async {
    name = existing?['name']?.toString() ?? name;
    final preset = existing == null ? presets[presetKey(name)] : null;
    String amount = existing?['amount']?.toString() ?? preset?['amount']?.toString() ?? '';
    String unit = existing?['unit']?.toString() ?? preset?['unit']?.toString() ?? 'г';
    String note = existing?['note']?.toString() ?? preset?['note']?.toString() ?? '';
    String time = existing?['time']?.toString() ?? TimeOfDay.now().format(context);
    bool track = existing?['macros'] is List || preset != null || RegExp(r'протеин|сывороточ|казеин|гейнер|изотоник|гель|декстрин|декстроза|масло|рыбий жир|коллаген', caseSensitive: false).hasMatch(name);
    String basis = existing?['basis']?.toString() ?? preset?['basis']?.toString() ?? (existing?['macros'] is List ? amount : '100');
    final macros = List<String>.generate(4, (i) => (existing?['reference']?[i] ?? existing?['macros']?[i] ?? preset?['reference']?[i])?.toString() ?? '');
    double? numValue(String v) { final n = double.tryParse(v.replaceAll(',', '.')); return n != null && n.isFinite && n >= 0 ? n : null; }
    double? total(int i) { final a = numValue(amount), b = numValue(basis), m = numValue(macros[i]); if (a == null || b == null || b <= 0 || m == null) return null; final t = a / b * m; return t.isFinite ? t : null; }
    bool remember = true;
    final form = GlobalKey<FormState>();
    final ok = await showDialog<bool>(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx, refresh) => AlertDialog(
      title: const Text('Запись приёма'),
      content: SizedBox(width: 420, child: SingleChildScrollView(child: Form(key: form, child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextFormField(initialValue: name, decoration: const InputDecoration(labelText: 'Название'), onChanged: (v) => name = v, validator: (v) => (v ?? '').trim().isEmpty ? 'Введите название' : null),
        TextFormField(initialValue: amount, decoration: const InputDecoration(labelText: 'Количество по этикетке'), keyboardType: const TextInputType.numberWithOptions(decimal: true), onChanged: (v) => refresh(() => amount = v), validator: (v) { final n = double.tryParse((v ?? '').replaceAll(',', '.')); return n == null || !n.isFinite || n <= 0 ? 'Введите количество' : null; }),
        DropdownButton<String>(isExpanded: true, value: unit, items: [for (final u in ['г','мг','мкг','мл','МЕ','капсула','таблетка','порция','мерная ложка','капля']) DropdownMenuItem(value: u, child: Text(u))], onChanged: (v) { if (v != null) refresh(() => unit = v); }),
        TextButton.icon(icon: const Icon(Icons.schedule), label: Text(time), onPressed: () async { final t = await showTimePicker(context: ctx, initialTime: TimeOfDay.now()); if (t != null && ctx.mounted) refresh(() => time = t.format(ctx)); }),
        SwitchListTile(title: const Text('Учитывать КБЖУ в питании'), value: track, onChanged: (v) => refresh(() => track = v)),
        if (track) ...[
          Text('КБЖУ по этикетке на указанное количество ($unit).'),
          TextFormField(initialValue: basis, decoration: InputDecoration(labelText: 'Количество по этикетке, $unit'), keyboardType: const TextInputType.numberWithOptions(decimal: true), onChanged: (v) => refresh(() => basis = v), validator: (v) => (numValue(v ?? '') ?? 0) <= 0 ? 'Введите число больше 0' : null),
          for (int i = 0; i < 4; i++) TextFormField(initialValue: macros[i], decoration: InputDecoration(labelText: ['Калории, ккал','Белки, г','Жиры, г','Углеводы, г'][i]), keyboardType: const TextInputType.numberWithOptions(decimal: true), onChanged: (v) => refresh(() => macros[i] = v), validator: (v) { final n = double.tryParse((v ?? '').replaceAll(',', '.')); return n == null || !n.isFinite || n < 0 ? 'Введите значение от 0' : null; }),
          const SizedBox(height: 12),
          const Text('КБЖУ фактической порции', style: TextStyle(fontWeight: FontWeight.bold)),
          for (int i = 0; i < 4; i++) Text('${['Калории','Белки','Жиры','Углеводы'][i]}: ${total(i)?.toStringAsFixed(1) ?? "—"}'),
          SwitchListTile(title: const Text('Запомнить данные для следующего приёма'), value: remember, onChanged: (v) => refresh(() => remember = v)),
        ],
        TextFormField(initialValue: note, decoration: const InputDecoration(labelText: 'Бренд / примечание'), onChanged: (v) => note = v),
      ])))),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Отмена')), FilledButton(onPressed: () { if (form.currentState!.validate() && (!track || List.generate(4, (i) => total(i)).every((v) => v != null))) Navigator.pop(ctx,true); }, child: const Text('Сохранить'))],
    )));
    if (!mounted || ok != true) return;
    final item = {'name':name.trim(),'amount':double.parse(amount.replaceAll(',','.')),'unit':unit,'time':time,'note':note,'date':key(day), if (track) 'macros': List.generate(4, (i) => total(i)!), if (track) 'basis': numValue(basis), if (track) 'reference': macros.map((v) => numValue(v)!).toList()};
    setState(() {
      if (track && remember) presets[presetKey(name)] = {'amount': item['amount'], 'unit': unit, 'note': note, 'basis': item['basis'], 'reference': item['reference']};
      if (existing == null) { entries.add(item); } else { entries[entries.indexOf(existing)] = item; }
      if (!catalog.values.expand((v) => v).any((v) => v.toLowerCase() == name.trim().toLowerCase()) && !own.any((v) => v.toLowerCase() == name.trim().toLowerCase())) own.add(name.trim());
    });
    await save();
  }
  @override
  Widget build(BuildContext context) {
    if (!ready) return error == null ? const CircularProgressIndicator() : TextButton(onPressed: load, child: Text(error!));
    final daily = entries.where((e) => e['date'] == key(day)).toList();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Спортивные добавки', style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold)),
      const Text('Дневник приёма · витамины и спортивное питание'),
      TextButton.icon(icon: const Icon(Icons.calendar_month), label: Text(key(day)), onPressed: () async { final d = await showDatePicker(context: context, initialDate: day, firstDate: DateTime(2000), lastDate: DateTime(2100)); if (d != null && mounted) setState(() => day = d); }),
      FilledButton.icon(onPressed: choose, icon: const Icon(Icons.add), label: const Text('Добавить приём')),
      Text('Записей за день: ${daily.length}'),
      for (final e in daily) Card(child: ListTile(title: Text(e['name'].toString()), subtitle: Text("${e['amount']} ${e['unit']} · ${e['time']}\n${e['note']}"), onTap: () => edit(existing:e), trailing: IconButton(icon: const Icon(Icons.delete_outline), onPressed: () async { setState(() => entries.remove(e)); await save(); }))),
      if (error != null) TextButton(onPressed: save, child: Text(error!)),
      const Text('Каталог предназначен для учёта, а не для рекомендаций. Указывайте фактическую дозу по этикетке. Не превышайте назначенные дозы. При включённом учёте КБЖУ автоматически добавляются в питание. Не записывайте ту же порцию повторно.'),
    ]);
  }
}
).hasMatch(value)) {
                accepted = true;
                Navigator.pop(ctx, value);
                break;
              }
            }
          },
        ))),
      ])),
      actions: [
        TextButton(onPressed: () { accepted = true; Navigator.pop(ctx); }, child: const Text('Отмена')),
        TextButton(onPressed: () { accepted = true; Navigator.pop(ctx, 'manual'); }, child: const Text('Ввести вручную')),
      ],
    ));
    if (!mounted || code == null) return;
    await lookupBarcode(meal, code == 'manual' ? null : code);
  }
  Future<void> lookupBarcode(String meal, [String? scanned]) async {
    String code = '';
    final picked = scanned ?? await showDialog<String>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Поиск по штрихкоду'),
      content: TextField(autofocus: true, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Цифры под штрихкодом'), onChanged: (v) => code = v.trim()),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Отмена')), FilledButton(onPressed: () => Navigator.pop(ctx,code), child: const Text('Найти'))],
    ));
    if (!mounted || picked == null) return;
    void message(String v) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(v))); }
    if (!RegExp(r'^(\d{8}|\d{12}|\d{13}|\d{14})$').hasMatch(picked)) { message('Введите корректный штрихкод'); return; }
    message('Поиск в Open Food Facts…');
    try {
      final uri = Uri.https('world.openfoodfacts.org', '/api/v2/product/$picked.json', {'fields':'product_name,product_name_ru,brands,nutriments'});
      final response = await http.get(uri).timeout(const Duration(seconds: 15));
      if (!mounted) return;
      if (response.statusCode == 404) { message('Продукт не найден. Добавьте его вручную.'); return; }
      if (response.statusCode != 200) { message('Сервис временно недоступен'); return; }
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      if (data['status'] != 1 || data['product'] is! Map) { message('Продукт не найден'); return; }
      final product = data['product'] as Map;
      final nutrients = product['nutriments'];
      final name = (product['product_name_ru'] ?? product['product_name'] ?? picked).toString();
      final brand = (product['brands'] ?? '').toString();
      final title = brand.isEmpty ? name : '$name · $brand';
      final values = <dynamic>[title];
      for (final k in ['energy-kcal_100g','proteins_100g','fat_100g','carbohydrates_100g']) {
        final v = nutrients is Map ? nutrients[k] : null;
        values.add(v is num && v.isFinite && v >= 0 ? v : '');
      }
      values.add('г');
      message('Проверьте КБЖУ и единицы по упаковке. Заполните отсутствующие значения.');
      await editFood(meal, null, values);
    } catch (_) { message('Не удалось подключиться к базе. Попробуйте позже или добавьте продукт вручную.'); }
  }
  List<double> recipeTotals(List<dynamic> ingredients) => List.generate(4, (i) => ingredients.fold<double>(0, (sum, e) => sum + (e['grams'] as num).toDouble() * (e['values'][i] as num).toDouble() / 100));
  Future<void> saveRecipes() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!await prefs.setString('recipes_v1', jsonEncode(recipes))) throw StateError('save');
    } catch (_) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Не удалось сохранить рецепты'))); }
  }
  Future<Map<String,dynamic>?> recipeIngredient(BuildContext parent, [dynamic existing]) async {
    List<dynamic>? food;
    if (existing == null) {
      String query = '';
      food = await showDialog<List<dynamic>>(context: parent, builder: (ctx) => StatefulBuilder(builder: (ctx, refresh) {
        final source = <List<dynamic>>[...foods, ...entries.reversed.map((e) => <dynamic>[e['name'], ...e['values'] as List, e['unit'] ?? 'г'])];
        final seen = <String>{};
        final visible = source.where((f) => seen.add(f[0].toString()) && query.toLowerCase().split(RegExp(r'\s+')).every((w) => f[0].toString().toLowerCase().contains(w))).toList();
        return AlertDialog(title: const Text('Ингредиент'), content: SizedBox(width: 460, height: 420, child: Column(children: [
          TextField(decoration: const InputDecoration(hintText: 'Поиск продукта'), onChanged: (v) => refresh(() => query = v)),
          Expanded(child: ListView.builder(itemCount: visible.length, itemBuilder: (ctx,i) => ListTile(title: Text(visible[i][0].toString()), onTap: () => Navigator.pop(ctx,visible[i])))),
        ])), actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Отмена')), TextButton(onPressed: () => Navigator.pop(ctx,<dynamic>[]), child: const Text('Свой ингредиент'))]);
      }));
      if (food == null || !parent.mounted) return null;
    }
    String name = existing?['name']?.toString() ?? (food!.isEmpty ? '' : food[0].toString());
    final values = List<String>.generate(5, (i) => i == 0 ? (existing?['grams']?.toString() ?? '100') : (existing != null ? existing['values'][i-1].toString() : food!.isEmpty ? '' : food[i].toString()));
    String unit = existing?['unit']?.toString() ?? (food != null && food.length > 5 ? food[5].toString() : 'г');
    final form = GlobalKey<FormState>();
    final ok = await showDialog<bool>(context: parent, builder: (ctx) => StatefulBuilder(builder: (ctx, refresh) => AlertDialog(title: const Text('Количество ингредиента'), content: SingleChildScrollView(child: Form(key: form, child: Column(mainAxisSize: MainAxisSize.min, children: [
      TextFormField(initialValue: name, decoration: const InputDecoration(labelText: 'Название'), onChanged: (v) => name = v, validator: (v) => (v ?? '').trim().isEmpty ? 'Введите название' : null),
      DropdownButton<String>(value: unit, items: const [DropdownMenuItem(value:'г',child:Text('Граммы')),DropdownMenuItem(value:'мл',child:Text('Миллилитры'))], onChanged: (v) { if(v != null) refresh(() => unit = v); }),
      Text('КБЖУ на 100 $unit — проверьте по упаковке'),
      for(int i=0;i<5;i++) TextFormField(initialValue: values[i], decoration: InputDecoration(labelText: i==0 ? 'Количество, $unit' : labels[i-1]), keyboardType: const TextInputType.numberWithOptions(decimal:true), onChanged:(v)=>values[i]=v, validator:(v){final n=double.tryParse((v??'').replaceAll(',','.'));return n==null || !n.isFinite || n<0 || (i==0 && n==0) ? 'Введите корректное число' : null;}),
    ]))), actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Отмена')),FilledButton(onPressed:(){if(form.currentState!.validate()) Navigator.pop(ctx,true);},child:const Text('Добавить'))])));
    if(ok!=true) return null;
    final nums=values.map((v)=>double.parse(v.replaceAll(',','.'))).toList();
    return {'name':name.trim(),'grams':nums.first,'unit':unit,'values':nums.sublist(1)};
  }
  Future<void> editRecipe([dynamic existing]) async {
    String name=existing?['name']?.toString() ?? '';
    String weight=existing?['weight']?.toString() ?? '';
    final ingredients=<dynamic>[...?existing?['ingredients'] as List?];
    final form=GlobalKey<FormState>();
    final ok=await showDialog<bool>(context:context,builder:(ctx)=>StatefulBuilder(builder:(ctx,refresh){
      final totals=recipeTotals(ingredients);
      final w=double.tryParse(weight.replaceAll(',','.'));
      return AlertDialog(title:const Text('Мой рецепт'),content:SizedBox(width:460,child:SingleChildScrollView(child:Form(key:form,child:Column(mainAxisSize:MainAxisSize.min,children:[
        TextFormField(initialValue:name,decoration:const InputDecoration(labelText:'Название блюда'),onChanged:(v)=>name=v,validator:(v)=>(v??'').trim().isEmpty?'Введите название':null),
        for(int i=0;i<ingredients.length;i++) ListTile(title:Text(ingredients[i]['name'].toString()),subtitle:Text("${ingredients[i]['grams']} ${ingredients[i]['unit']}"),onTap:()async{final e=await recipeIngredient(ctx,ingredients[i]);if(e!=null&&ctx.mounted)refresh(()=>ingredients[i]=e);},trailing:IconButton(icon:const Icon(Icons.delete_outline),onPressed:()=>refresh(()=>ingredients.removeAt(i)))),
        OutlinedButton.icon(onPressed:()async{final e=await recipeIngredient(ctx);if(e!=null&&ctx.mounted)refresh(()=>ingredients.add(e));},icon:const Icon(Icons.add),label:const Text('Добавить ингредиент')),
        TextFormField(initialValue:weight,decoration:const InputDecoration(labelText:'Вес готового блюда, г'),keyboardType:const TextInputType.numberWithOptions(decimal:true),onChanged:(v)=>refresh(()=>weight=v),validator:(v){final n=double.tryParse((v??'').replaceAll(',','.'));return n==null||!n.isFinite||n<=0?'Введите вес больше нуля':null;}),
        const SizedBox(height:12),const Text('КБЖУ всего блюда'),
        for(int i=0;i<4;i++) Text('${labels[i]}: ${totals[i].toStringAsFixed(1)}'),
        if(w!=null&&w.isFinite&&w>0) ...[const Text('На 100 г готового блюда'),for(int i=0;i<4;i++) Text('${labels[i]}: ${(totals[i]*100/w).toStringAsFixed(1)}')],
      ])))),actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Отмена')),FilledButton(onPressed:ingredients.isEmpty?null:(){if(form.currentState!.validate())Navigator.pop(ctx,true);},child:const Text('Сохранить'))]);
    }));
    if(!mounted||ok!=true)return;
    final item={'name':name.trim(),'weight':double.parse(weight.replaceAll(',','.')),'ingredients':ingredients};
    setState((){if(existing==null){recipes.add(item);}else{recipes[recipes.indexOf(existing)]=item;}});
    await saveRecipes();
  }
  Future<void> myRecipes([String? meal]) async {
    final selected=await showDialog<dynamic>(context:context,builder:(ctx)=>AlertDialog(title:const Text('Мои рецепты'),content:SizedBox(width:460,child:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[
      if(recipes.isEmpty)const Text('Пока нет рецептов'),
      for(final r in recipes) ListTile(title:Text(r['name'].toString()),subtitle:Text("${r['weight']} г · ${recipeTotals(r['ingredients'] as List)[0].toStringAsFixed(1)} ккал всего"),onTap:()=>Navigator.pop(ctx,{'action':meal==null?'edit':'use','recipe':r}),trailing:PopupMenuButton<String>(onSelected:(v)=>Navigator.pop(ctx,{'action':v,'recipe':r}),itemBuilder:(_)=>const [PopupMenuItem(value:'edit',child:Text('Редактировать')),PopupMenuItem(value:'delete',child:Text('Удалить'))])),
    ]))),actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Закрыть')),FilledButton(onPressed:()=>Navigator.pop(ctx,{'action':'new'}),child:const Text('Создать рецепт'))]));
    if(!mounted||selected==null)return;
    final r=selected['recipe'];
    switch(selected['action']){
      case 'new': await editRecipe(); break;
      case 'edit': await editRecipe(r); break;
      case 'delete':
        final yes=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:const Text('Удалить рецепт?'),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Отмена')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Удалить'))]));
        if(mounted&&yes==true){setState(()=>recipes.remove(r));await saveRecipes();} break;
      case 'use':
        if(meal!=null)await editFood(meal,null,<dynamic>[r['name'],...recipeTotals(r['ingredients'] as List).map((v)=>v*100/(r['weight'] as num)), 'г']); break;
    }
  }
  Future<void> chooseFood(String meal) async {
    String query = '';
    int mode = 0;
    final recent = <List<dynamic>>[];
    final seen = <String>{};
    for (final e in entries.reversed) {
      final name = e['name'] as String;
      if (seen.add(name)) recent.add([name, ...e['values'] as List]);
    }
    final all = <List<dynamic>>[...foods, ...recent.where((r) => !foods.any((f) => f[0] == r[0]))];
    final picked = await showDialog<List<dynamic>>(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx, refresh) {
      final source = mode == 2 ? recent : mode == 1 ? all.where((f) => favorites.contains(f[0])) : all;
      final words = query.toLowerCase().replaceAll('ё','е').trim().split(RegExp(r'\s+'));
      final visible = source.where((f) => words.every((w) => f[0].toString().toLowerCase().replaceAll('ё','е').contains(w))).toList();
      visible.sort((a,b) => a[0].toString().compareTo(b[0].toString()));
      return AlertDialog(title: const Text('Каталог продуктов'),
        content: SizedBox(width: 480, height: 420, child: Column(children: [
          TextField(autofocus: true, decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Поиск продукта'), onChanged: (v) => refresh(() => query = v)),
          Wrap(spacing: 6, children: [
            for (int i = 0; i < 3; i++) ChoiceChip(label: Text(['Все','Избранное','Недавние'][i]), selected: mode == i, onSelected: (_) => refresh(() => mode = i)),
          ]),
          const Text('1000 продуктов · русские и английские названия. USDA: значения на 100 г; сверяйте этикетку.', style: TextStyle(color: Colors.white60)),
          Expanded(child: ListView(children: [
            if (visible.isEmpty) const Text('Продукты не найдены'),
            for (final f in visible) ListTile(title: Text(f[0] as String),
              subtitle: Text('${f[1]} ккал · Б ${f[2]} · Ж ${f[3]} · У ${f[4]}${f.length > 6 ? " · ${f[6]}" : ""}'),
              onTap: () => Navigator.pop(ctx, f),
              trailing: IconButton(icon: Icon(favorites.contains(f[0]) ? Icons.star : Icons.star_border, color: _orange), onPressed: () {
                refresh(() { if (!favorites.add(f[0] as String)) favorites.remove(f[0]); });
                save();
              })),
          ])),
        ])),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Отмена')), TextButton(onPressed: () => Navigator.pop(ctx, <dynamic>['__recipe__']), child: const Text('Рецепты')), TextButton(onPressed: () => Navigator.pop(ctx, <dynamic>['__barcode__']), child: const Text('Штрихкод')), TextButton(onPressed: () => Navigator.pop(ctx, <dynamic>[]), child: const Text('Свой продукт'))]);
    }));
    if (!mounted || picked == null) return;
    if (picked.isEmpty) { await editFood(meal); return; }
    if (picked.length == 1 && picked[0] == '__recipe__') { await myRecipes(meal); return; }
    if (picked.length == 1 && picked[0] == '__barcode__') { await lookupBarcode(meal); return; }
    await editFood(meal, null, picked);
  }
  bool isDrink(String name) => RegExp(r'вода|сок|молоко|кефир|ряженка|сливки|кофе|чай|напиток|лимонад|компот|морс|квас', caseSensitive: false).hasMatch(name);
  String portionValue(String amount, String nutrient) {
    final a = double.tryParse(amount.replaceAll(',', '.'));
    final n = double.tryParse(nutrient.replaceAll(',', '.'));
    if (a == null || n == null || !a.isFinite || !n.isFinite || a < 0 || n < 0) return '—';
    final total = a * n / 100;
    return total.isFinite ? total.toStringAsFixed(1) : '—';
  }
  Future<void> editFood(String meal, [dynamic existing, List<dynamic>? preset]) async {
    String name = existing?['name']?.toString() ?? preset?[0]?.toString() ?? '';
    final values = <String>[existing?['grams']?.toString() ?? '100', for (int i = 0; i < 4; i++) existing == null ? (preset == null ? '' : preset[i+1].toString()) : existing['values'][i].toString()];
    String unit = existing?['unit']?.toString() ?? (preset != null && preset.length > 5 ? preset[5].toString() : (isDrink(name) ? 'мл' : 'г'));
    final form = GlobalKey<FormState>();
    final ok = await showDialog<bool>(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx, refresh) => AlertDialog(
      title: Text(existing == null ? 'Добавить продукт' : 'Изменить продукт'),
      content: SizedBox(width: 420, child: SingleChildScrollView(child: Form(key: form, child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextFormField(initialValue: name, decoration: const InputDecoration(labelText: 'Название продукта'), onChanged: (v) => name = v, validator: (v) => (v ?? '').trim().isEmpty ? 'Введите название' : null),
        DropdownButton<String>(value: unit, items: const [DropdownMenuItem(value: 'г', child: Text('Граммы')), DropdownMenuItem(value: 'мл', child: Text('Миллилитры'))], onChanged: (v) { if (v != null) refresh(() => unit = v); }),
        Text('Укажите КБЖУ на 100 $unit с упаковки продукта.'),
        for (int i = 0; i < 5; i++) TextFormField(initialValue: values[i], decoration: InputDecoration(labelText: i == 0 ? 'Порция, $unit' : labels[i-1]),
          keyboardType: const TextInputType.numberWithOptions(decimal: true), onChanged: (v) => refresh(() => values[i] = v),
          validator: (v) { final n = double.tryParse((v ?? '').replaceAll(',', '.')); return n == null || !n.isFinite || n < 0 || (i == 0 && n == 0) ? 'Введите корректное число' : null; }),
        const SizedBox(height: 16),
        Text('КБЖУ на порцию: ${values[0]} $unit', style: const TextStyle(fontWeight: FontWeight.bold)),
        for (int i = 1; i < 5; i++)
          Text('${labels[i-1]}: ${portionValue(values[0], values[i])} ${i == 1 ? 'ккал' : 'г'}'),
      ])))),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Отмена')),
        FilledButton(onPressed: () { if (form.currentState!.validate()) Navigator.pop(ctx, true); }, child: const Text('Сохранить'))],
    )));
    if (!mounted || ok != true) return;
    final nums = values.map((v) => double.parse(v.replaceAll(',', '.'))).toList();
    final item = {'name': name.trim(), 'date': key(day), 'meal': meal, 'grams': nums.first, 'unit': unit, 'values': nums.sublist(1)};
    setState(() { if (existing == null) { entries.add(item); } else { entries[entries.indexOf(existing)] = item; } });
    await save();
  }
  @override
  Widget build(BuildContext context) {
    if (!ready) return error == null ? const Center(child: CircularProgressIndicator()) : TextButton(onPressed: load, child: Text(error!));
    final daily = entries.where((e) => e['date'] == key(day)).toList();
    final suppDaily = supplements.where((e) => e['date'] == key(day) && e['macros'] is List).toList();
    final totals = List.generate(4, (i) => daily.fold<double>(0, (sum, e) => sum + amount(e, i)) + suppDaily.fold<double>(0, (sum,e) => sum + (e['macros'][i] as num).toDouble()));
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(widget.summaryOnly ? 'Питание сегодня' : 'Питание', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
      if (!widget.summaryOnly) Wrap(spacing: 8, children: [
        OutlinedButton.icon(icon: const Icon(Icons.calendar_today), label: Text(key(day)), onPressed: () async {
          final picked = await showDatePicker(context: context, initialDate: day, firstDate: DateTime(2000), lastDate: DateTime(2100));
          if (mounted && picked != null) setState(() => day = picked);
        }),
        TextButton(onPressed: editGoals, child: const Text('Цели КБЖУ')),
        OutlinedButton.icon(onPressed: () => myRecipes(), icon: const Icon(Icons.menu_book), label: const Text('Мои рецепты')),
      ]),
      Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        for (int i = 0; i < 4; i++) ...[
          Text('${labels[i]}: ${totals[i].toStringAsFixed(1)} / ${goals[i]}'),
          const SizedBox(height: 6),
          LinearProgressIndicator(value: (totals[i] / (goals[i] as num)).clamp(0.0, 1.0).toDouble(), color: [_orange, _orange, Colors.amber, Colors.lightBlue][i]),
          const SizedBox(height: 12),
        ],
      ]))),
      if (error != null) TextButton(onPressed: save, child: Text(error!)),
      if (!widget.summaryOnly) const WaterDiary(),
      if (!widget.summaryOnly && suppDaily.isNotEmpty) Card(child: Padding(padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Спортивные добавки · учтены автоматически', style: TextStyle(fontWeight: FontWeight.bold)),
        for (final e in suppDaily) ListTile(title: Text(e['name'].toString()), subtitle: Text("${e['macros'][0]} ккал · Б ${e['macros'][1]} · Ж ${e['macros'][2]} · У ${e['macros'][3]} г")),
        const Text('Редактирование и удаление — в разделе Добавки.'),
      ]))),
      if (!widget.summaryOnly) for (final meal in meals) Card(child: Padding(padding: const EdgeInsets.all(12), child: Column(children: [
        Row(children: [Expanded(child: Text(meal, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))), IconButton(onPressed: () => chooseFood(meal), icon: const Icon(Icons.add_circle_outline), tooltip: 'Добавить продукт')]),
        for (final e in daily.where((e) => e['meal'] == meal)) ListTile(
          title: Text(e['name'] as String),
          subtitle: Text('${e['grams']} ${e['unit'] ?? 'г'} · ${amount(e, 0).toStringAsFixed(1)} ккал'),
          onTap: () => editFood(meal, e),
          trailing: IconButton(icon: const Icon(Icons.delete_outline), onPressed: () async {
            final yes = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(title: const Text('Удалить продукт?'), actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Отмена')), FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Удалить'))]));
            if (mounted && yes == true) { setState(() => entries.remove(e)); await save(); }
          }),
        ),
      ]))),
    ]);
  }
}

class NutritionProfile extends StatefulWidget {
  const NutritionProfile({super.key});
  @override
  State<NutritionProfile> createState() => _NutritionProfileState();
}
class _NutritionProfileState extends State<NutritionProfile> {
  final form = GlobalKey<FormState>();
  final fields = List.generate(4, (_) => TextEditingController());
  final labels = ['Возраст, лет', 'Рост, см', 'Текущий вес, кг', 'Желаемый вес, кг'];
  int sex = 0, activity = 1, goal = 1;
  bool ready = false;
  List<double>? result;
  String? error;
  @override
  void initState() { super.initState(); load(); }
  Future<void> load() async {
    try {
      final p = await SharedPreferences.getInstance();
      final data = jsonDecode(p.getString('nutrition_profile_v1') ?? '{}') as Map;
      if (!mounted) return;
      setState(() {
        for (int i = 0; i < 4; i++) { fields[i].text = (data['fields'] as List?)?[i]?.toString() ?? ''; }
        sex = data['sex'] as int? ?? 0;
        activity = data['activity'] as int? ?? 1;
        goal = data['goal'] as int? ?? 1;
        ready = true;
      });
    } catch (_) { if (mounted) setState(() => error = 'Ошибка загрузки профиля'); }
  }
  @override
  void dispose() { for (final c in fields) { c.dispose(); } super.dispose(); }
  double number(int i) => double.parse(fields[i].text.replaceAll(',', '.'));
  void calculate() {
    if (!form.currentState!.validate()) return;
    final age = number(0), height = number(1), weight = number(2);
    final bmr = 10 * weight + 6.25 * height - 5 * age + (sex == 0 ? 5 : -161);
    final maintenance = bmr * [1.2, 1.375, 1.55, 1.725, 1.9][activity];
    final kcal = (maintenance * [0.9, 1.0, 1.1][goal]).roundToDouble();
    final protein = weight * 1.6;
    final fat = kcal * 0.30 / 9;
    final carbs = (kcal - protein * 4 - fat * 9) / 4;
    if (carbs <= 0 || kcal < 1200) {
      setState(() { result = null; error = 'Для этих параметров нужна индивидуальная оценка специалиста.'; }); return;
    }
    setState(() { result = [kcal, protein.roundToDouble(), fat.roundToDouble(), carbs.roundToDouble()]; error = null; });
  }
  Future<void> save({bool apply = false}) async {
    if (!form.currentState!.validate()) return;
    if (apply && result == null) return;
    try {
      final p = await SharedPreferences.getInstance();
      final ok = await p.setString('nutrition_profile_v1', jsonEncode({'fields': fields.map((c) => c.text).toList(), 'sex': sex, 'activity': activity, 'goal': goal}));
      if (!ok) throw StateError('save');
      if (apply && !await p.setString('nutrition_goals_v1', jsonEncode(result))) throw StateError('save');
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(apply ? 'Цели перенесены в дневник питания' : 'Профиль сохранён')));
    } catch (_) { if (mounted) setState(() => error = 'Ошибка сохранения'); }
  }
  Widget choice(String label, int value, List<String> options, ValueChanged<int> update) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(label),
    DropdownButton<int>(isExpanded: true, value: value, items: [for (int i = 0; i < options.length; i++) DropdownMenuItem(value: i, child: Text(options[i]))], onChanged: (v) { if (v != null) setState(() { update(v); result = null; }); }),
  ]);
  @override
  Widget build(BuildContext context) {
    if (!ready) return error == null ? const CircularProgressIndicator() : TextButton(onPressed: load, child: Text(error!));
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Профиль', style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold)),
      const Text('Персональный расчёт КБЖУ · для взрослых'),
      Card(child: Padding(padding: const EdgeInsets.all(16), child: Form(key: form, child: Column(children: [
        choice('Пол для формулы', sex, ['Мужской','Женский'], (v) => sex = v),
        for (int i = 0; i < 4; i++) TextFormField(controller: fields[i], decoration: InputDecoration(labelText: labels[i]), keyboardType: const TextInputType.numberWithOptions(decimal: true), onChanged: (_) => setState(() => result = null), validator: (v) {
          final n = double.tryParse((v ?? '').replaceAll(',', '.'));
          final min = [18, 100, 30, 30][i], max = [100, 250, 350, 350][i];
          return n == null || !n.isFinite || n < min || n > max ? 'Допустимый диапазон: $min–$max' : null;
        }),
        const SizedBox(height: 12),
        choice('Активность', activity, ['Минимальная','Лёгкая','Средняя','Высокая','Очень высокая'], (v) => activity = v),
        choice('Цель', goal, ['Снижение веса','Поддержание веса','Набор массы'], (v) => goal = v),
        Wrap(spacing: 8, children: [FilledButton(onPressed: calculate, child: const Text('Рассчитать')), OutlinedButton(onPressed: () => save(), child: const Text('Сохранить профиль'))]),
      ])))),
      if (error != null) Text(error!, style: const TextStyle(color: Colors.redAccent)),
      if (result != null) Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Ориентировочная дневная норма', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        for (int i = 0; i < 4; i++) Text('${['Калории','Белки','Жиры','Углеводы'][i]}: ${result![i].toStringAsFixed(0)} ${i == 0 ? 'ккал' : 'г'}'),
        FilledButton(onPressed: () => save(apply: true), child: const Text('Применить в питании')),
      ]))),
      const Text('Расчёт по Миффлину — Сан Жеору. Цель меняет калории на 10%. Желаемый вес сохраняется как ориентир и не входит в формулу. Не предназначено для беременности, кормления грудью или лечебного питания. При медицинских ограничениях согласуйте цели со специалистом.'),
    ]);
  }
}

class WaterDiary extends StatefulWidget {
  const WaterDiary({super.key});
  @override
  State<WaterDiary> createState() => _WaterDiaryState();
}
class _WaterDiaryState extends State<WaterDiary> {
  Map<String,dynamic> days = {};
  int target = 0;
  int? custom;
  bool ready = false;
  String? error;
  String get today => DateTime.now().toIso8601String().substring(0,10);
  @override
  void initState() { super.initState(); load(); }
  Future<void> load() async {
    try {
      final p = await SharedPreferences.getInstance();
      final profile = jsonDecode(p.getString('nutrition_profile_v1') ?? '{}') as Map;
      final fields = profile['fields'] as List?;
      final weight = fields == null ? null : double.tryParse(fields[2].toString().replaceAll(',', '.'));
      final data = jsonDecode(p.getString('water_days_v1') ?? '{}') as Map<String,dynamic>;
      if (mounted) setState(() { days = data; custom = p.getInt('water_goal_v1'); target = weight != null && weight.isFinite && weight > 0 ? (weight * 30).round() : 0; ready = true; error = null; });
    } catch (_) { if (mounted) setState(() => error = 'Ошибка загрузки воды'); }
  }
  Future<void> save() async {
    try {
      final p = await SharedPreferences.getInstance();
      final ok = await p.setString('water_days_v1', jsonEncode(days));
      final ok2 = custom == null ? await p.remove('water_goal_v1') : await p.setInt('water_goal_v1', custom!);
      if (!ok || !ok2) throw StateError('save');
      if (mounted) setState(() => error = null);
    } catch (_) { if (mounted) setState(() => error = 'Ошибка сохранения воды'); }
  }
  void add(int ml) {
    setState(() => days[today] = ((days[today] as num? ?? 0).toInt() + ml).clamp(0, 100000));
    save();
  }
  Future<void> input(bool goal) async {
    String value = '';
    final form = GlobalKey<FormState>();
    final n = await showDialog<int>(context: context, builder: (ctx) => AlertDialog(
      title: Text(goal ? 'Дневная цель воды' : 'Количество воды'),
      content: Form(key: form, child: TextFormField(autofocus: true, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Миллилитры'), onChanged: (v) => value = v, validator: (v) { final n = int.tryParse(v ?? ''); return n == null || n <= 0 || n > 20000 ? 'Введите число от 1 до 20000' : null; })),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Отмена')), FilledButton(onPressed: () { if (form.currentState!.validate()) Navigator.pop(ctx, int.parse(value)); }, child: const Text('Сохранить'))],
    ));
    if (!mounted || n == null) return;
    if (goal) { setState(() => custom = n); await save(); } else { add(n); }
  }
  @override
  Widget build(BuildContext context) {
    if (!ready) return error == null ? const CircularProgressIndicator() : TextButton(onPressed: load, child: Text(error!));
    final ml = (days[today] as num? ?? 0).toInt();
    final goal = custom ?? target;
    return Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Питьевая вода', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
      Text('$ml / ${goal > 0 ? goal.toString() : "—"} мл'),
      LinearProgressIndicator(value: goal > 0 ? (ml / goal).clamp(0.0, 1.0).toDouble() : 0, color: Colors.lightBlue),
      Text(goal == 0 ? 'Укажите вес в профиле или задайте цель вручную.' : 'Ориентир: 30 мл/кг. Это не обязательная норма; учитывайте другие жидкости, активность и ограничения врача.'),
      Wrap(spacing: 8, children: [
        for (final n in [150,250,500]) OutlinedButton(onPressed: () => add(n), child: Text('+$n мл')),
        TextButton(onPressed: () => input(false), child: const Text('Свой объём')),
        TextButton(onPressed: () => add(-250), child: const Text('−250 мл')),
        TextButton(onPressed: () => input(true), child: const Text('Изменить цель')),
        if (custom != null) TextButton(onPressed: () { setState(() => custom = null); save(); }, child: const Text('Автоцель')),
      ]),
      if (error != null) TextButton(onPressed: save, child: Text(error!)),
    ])));
  }
}

class SupplementDiary extends StatefulWidget {
  const SupplementDiary({super.key});
  @override
  State<SupplementDiary> createState() => _SupplementDiaryState();
}
class _SupplementDiaryState extends State<SupplementDiary> {
  static const catalog = <String,List<String>>{
'Протеин и питание': ['Сывороточный концентрат','Сывороточный изолят','Сывороточный гидролизат','Казеин','Молочный протеин','Яичный протеин','Соевый протеин','Гороховый протеин','Рисовый протеин','Конопляный протеин','Растительный протеиновый комплекс','Гейнер','Протеиновый батончик','Коллагеновые пептиды'],
'Аминокислоты': ['BCAA','EAA','Лейцин','Изолейцин','Валин','Глютамин','Аргинин','Цитруллин','Цитруллин малат','Бета-аланин','Таурин','Глицин','Тирозин','Лизин','Триптофан','Карнитин'],
'Креатин': ['Креатин моногидрат','Креатин гидрохлорид','Креатин цитрат','Креатин малат','Буферизованный креатин'],
'Витамины': ['Витамин A','Витамин B1','Витамин B2','Витамин B3','Витамин B5','Витамин B6','Витамин B7','Витамин B9','Витамин B12','Витамин C','Витамин D2','Витамин D3','Витамин E','Витамин K1','Витамин K2','B-комплекс','Мультивитамины'],
'Минералы и электролиты': ['Магний','Магний цитрат','Магний глицинат','Кальций','Цинк','Железо','Селен','Йод','Медь','Марганец','Хром','Молибден','Калий','Натрий','Фосфор','Электролитный комплекс'],
'Жирные кислоты': ['Омега-3','EPA','DHA','Рыбий жир','Масло водорослей','Омега-6','Омега-9','Льняное масло','MCT масло'],
'Выносливость и энергия': ['Изотоник','Углеводный гель','Мальтодекстрин','Декстроза','Циклический декстрин','Предтренировочный комплекс','Кофеин','Свекольный концентрат'],
'Другие добавки': ['Коэнзим Q10','Глюкозамин','Хондроитин','MSM','Пробиотики','Пребиотики','Псиллиум','Пищеварительные ферменты','Лецитин','Холин','Инозитол','Лактаза'],
  };
  List<dynamic> entries = [];
  List<String> own = [];
  Map<String,dynamic> presets = {};
  String presetKey(String name) => name.trim().toLowerCase();
  DateTime day = DateTime.now();
  bool ready = false;
  String? error;
  String key(DateTime d) => d.toIso8601String().substring(0,10);
  @override
  void initState() { super.initState(); load(); }
  Future<void> load() async {
    try {
      final p = await SharedPreferences.getInstance();
      final data = jsonDecode(p.getString('supplements_v1') ?? '[]') as List;
      if (mounted) setState(() { entries = data; presets = jsonDecode(p.getString('supplement_presets_v1') ?? '{}') as Map<String,dynamic>; own = p.getStringList('supplement_custom_v1') ?? []; ready = true; error = null; });
    } catch (_) { if (mounted) setState(() => error = 'Ошибка загрузки'); }
  }
  Future<void> save() async {
    try {
      final p = await SharedPreferences.getInstance();
      if (!await p.setString('supplements_v1', jsonEncode(entries))) throw StateError('save');
      if (!await p.setString('supplement_presets_v1', jsonEncode(presets))) throw StateError('save');
      if (!await p.setStringList('supplement_custom_v1', own)) throw StateError('save');
      if (mounted) setState(() => error = null);
    } catch (_) { if (mounted) setState(() => error = 'Ошибка сохранения'); }
  }
  Future<void> choose() async {
    String q = '';
    final name = await showDialog<String>(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx, refresh) => AlertDialog(
      title: const Text('Каталог добавок'),
      content: SizedBox(width: 440, child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(decoration: const InputDecoration(labelText: 'Поиск', prefixIcon: Icon(Icons.search)), onChanged: (v) => refresh(() => q = v.toLowerCase().trim())),
        for (final g in {...catalog, 'Мои добавки': own}.entries)
          if (g.value.any((v) => v.toLowerCase().contains(q))) ExpansionTile(key: ValueKey(g.key + (q.isEmpty ? 'all' : 'search')), initiallyExpanded: q.isNotEmpty, title: Text(g.key), children: [
            for (final n in g.value.where((v) => v.toLowerCase().contains(q))) ListTile(title: Text(n), onTap: () => Navigator.pop(ctx,n)),
          ]),
      ]))),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Отмена')), FilledButton(onPressed: () => Navigator.pop(ctx,''), child: const Text('Своя добавка'))],
    )));
    if (mounted && name != null) await edit(name: name);
  }
  Future<void> edit({String name = '', dynamic existing}) async {
    name = existing?['name']?.toString() ?? name;
    final preset = existing == null ? presets[presetKey(name)] : null;
    String amount = existing?['amount']?.toString() ?? preset?['amount']?.toString() ?? '';
    String unit = existing?['unit']?.toString() ?? preset?['unit']?.toString() ?? 'г';
    String note = existing?['note']?.toString() ?? preset?['note']?.toString() ?? '';
    String time = existing?['time']?.toString() ?? TimeOfDay.now().format(context);
    bool track = existing?['macros'] is List || preset != null || RegExp(r'протеин|сывороточ|казеин|гейнер|изотоник|гель|декстрин|декстроза|масло|рыбий жир|коллаген', caseSensitive: false).hasMatch(name);
    String basis = existing?['basis']?.toString() ?? preset?['basis']?.toString() ?? (existing?['macros'] is List ? amount : '100');
    final macros = List<String>.generate(4, (i) => (existing?['reference']?[i] ?? existing?['macros']?[i] ?? preset?['reference']?[i])?.toString() ?? '');
    double? numValue(String v) { final n = double.tryParse(v.replaceAll(',', '.')); return n != null && n.isFinite && n >= 0 ? n : null; }
    double? total(int i) { final a = numValue(amount), b = numValue(basis), m = numValue(macros[i]); if (a == null || b == null || b <= 0 || m == null) return null; final t = a / b * m; return t.isFinite ? t : null; }
    bool remember = true;
    final form = GlobalKey<FormState>();
    final ok = await showDialog<bool>(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx, refresh) => AlertDialog(
      title: const Text('Запись приёма'),
      content: SizedBox(width: 420, child: SingleChildScrollView(child: Form(key: form, child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextFormField(initialValue: name, decoration: const InputDecoration(labelText: 'Название'), onChanged: (v) => name = v, validator: (v) => (v ?? '').trim().isEmpty ? 'Введите название' : null),
        TextFormField(initialValue: amount, decoration: const InputDecoration(labelText: 'Количество по этикетке'), keyboardType: const TextInputType.numberWithOptions(decimal: true), onChanged: (v) => refresh(() => amount = v), validator: (v) { final n = double.tryParse((v ?? '').replaceAll(',', '.')); return n == null || !n.isFinite || n <= 0 ? 'Введите количество' : null; }),
        DropdownButton<String>(isExpanded: true, value: unit, items: [for (final u in ['г','мг','мкг','мл','МЕ','капсула','таблетка','порция','мерная ложка','капля']) DropdownMenuItem(value: u, child: Text(u))], onChanged: (v) { if (v != null) refresh(() => unit = v); }),
        TextButton.icon(icon: const Icon(Icons.schedule), label: Text(time), onPressed: () async { final t = await showTimePicker(context: ctx, initialTime: TimeOfDay.now()); if (t != null && ctx.mounted) refresh(() => time = t.format(ctx)); }),
        SwitchListTile(title: const Text('Учитывать КБЖУ в питании'), value: track, onChanged: (v) => refresh(() => track = v)),
        if (track) ...[
          Text('КБЖУ по этикетке на указанное количество ($unit).'),
          TextFormField(initialValue: basis, decoration: InputDecoration(labelText: 'Количество по этикетке, $unit'), keyboardType: const TextInputType.numberWithOptions(decimal: true), onChanged: (v) => refresh(() => basis = v), validator: (v) => (numValue(v ?? '') ?? 0) <= 0 ? 'Введите число больше 0' : null),
          for (int i = 0; i < 4; i++) TextFormField(initialValue: macros[i], decoration: InputDecoration(labelText: ['Калории, ккал','Белки, г','Жиры, г','Углеводы, г'][i]), keyboardType: const TextInputType.numberWithOptions(decimal: true), onChanged: (v) => refresh(() => macros[i] = v), validator: (v) { final n = double.tryParse((v ?? '').replaceAll(',', '.')); return n == null || !n.isFinite || n < 0 ? 'Введите значение от 0' : null; }),
          const SizedBox(height: 12),
          const Text('КБЖУ фактической порции', style: TextStyle(fontWeight: FontWeight.bold)),
          for (int i = 0; i < 4; i++) Text('${['Калории','Белки','Жиры','Углеводы'][i]}: ${total(i)?.toStringAsFixed(1) ?? "—"}'),
          SwitchListTile(title: const Text('Запомнить данные для следующего приёма'), value: remember, onChanged: (v) => refresh(() => remember = v)),
        ],
        TextFormField(initialValue: note, decoration: const InputDecoration(labelText: 'Бренд / примечание'), onChanged: (v) => note = v),
      ])))),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Отмена')), FilledButton(onPressed: () { if (form.currentState!.validate() && (!track || List.generate(4, (i) => total(i)).every((v) => v != null))) Navigator.pop(ctx,true); }, child: const Text('Сохранить'))],
    )));
    if (!mounted || ok != true) return;
    final item = {'name':name.trim(),'amount':double.parse(amount.replaceAll(',','.')),'unit':unit,'time':time,'note':note,'date':key(day), if (track) 'macros': List.generate(4, (i) => total(i)!), if (track) 'basis': numValue(basis), if (track) 'reference': macros.map((v) => numValue(v)!).toList()};
    setState(() {
      if (track && remember) presets[presetKey(name)] = {'amount': item['amount'], 'unit': unit, 'note': note, 'basis': item['basis'], 'reference': item['reference']};
      if (existing == null) { entries.add(item); } else { entries[entries.indexOf(existing)] = item; }
      if (!catalog.values.expand((v) => v).any((v) => v.toLowerCase() == name.trim().toLowerCase()) && !own.any((v) => v.toLowerCase() == name.trim().toLowerCase())) own.add(name.trim());
    });
    await save();
  }
  @override
  Widget build(BuildContext context) {
    if (!ready) return error == null ? const CircularProgressIndicator() : TextButton(onPressed: load, child: Text(error!));
    final daily = entries.where((e) => e['date'] == key(day)).toList();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Спортивные добавки', style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold)),
      const Text('Дневник приёма · витамины и спортивное питание'),
      TextButton.icon(icon: const Icon(Icons.calendar_month), label: Text(key(day)), onPressed: () async { final d = await showDatePicker(context: context, initialDate: day, firstDate: DateTime(2000), lastDate: DateTime(2100)); if (d != null && mounted) setState(() => day = d); }),
      FilledButton.icon(onPressed: choose, icon: const Icon(Icons.add), label: const Text('Добавить приём')),
      Text('Записей за день: ${daily.length}'),
      for (final e in daily) Card(child: ListTile(title: Text(e['name'].toString()), subtitle: Text("${e['amount']} ${e['unit']} · ${e['time']}\n${e['note']}"), onTap: () => edit(existing:e), trailing: IconButton(icon: const Icon(Icons.delete_outline), onPressed: () async { setState(() => entries.remove(e)); await save(); }))),
      if (error != null) TextButton(onPressed: save, child: Text(error!)),
      const Text('Каталог предназначен для учёта, а не для рекомендаций. Указывайте фактическую дозу по этикетке. Не превышайте назначенные дозы. При включённом учёте КБЖУ автоматически добавляются в питание. Не записывайте ту же порцию повторно.'),
    ]);
  }
}
