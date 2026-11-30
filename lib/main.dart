import 'dart:async';
import 'dart:convert';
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
      if (mounted) setState(() { entries = e; supplements = supp; goals = g; favorites = (p.getStringList('nutrition_favorites_v1') ?? []).toSet(); ready = true; error = null; });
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
          const Text('Ориентировочные КБЖУ на 100 г', style: TextStyle(color: Colors.white60)),
          Expanded(child: ListView(children: [
            if (visible.isEmpty) const Text('Продукты не найдены'),
            for (final f in visible) ListTile(title: Text(f[0] as String),
              subtitle: Text('${f[1]} ккал · Б ${f[2]} · Ж ${f[3]} · У ${f[4]}'),
              onTap: () => Navigator.pop(ctx, f),
              trailing: IconButton(icon: Icon(favorites.contains(f[0]) ? Icons.star : Icons.star_border, color: _orange), onPressed: () {
                refresh(() { if (!favorites.add(f[0] as String)) favorites.remove(f[0]); });
                save();
              })),
          ])),
        ])),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Отмена')), TextButton(onPressed: () => Navigator.pop(ctx, <dynamic>[]), child: const Text('Свой продукт'))]);
    }));
    if (!mounted || picked == null) return;
    if (picked.isEmpty) { await editFood(meal); return; }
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
    String unit = existing?['unit']?.toString() ?? (isDrink(name) ? 'мл' : 'г');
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
