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
  int _water = 1250;
  bool _workoutStarted = false;
  final _sets = [
    WorkoutSet(weight: 60, reps: 12),
    WorkoutSet(weight: 70, reps: 10),
    WorkoutSet(weight: 70, reps: 10),
  ];

  void _startWorkout() {
    setState(() {
      _workoutStarted = true;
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

  Widget _waterCard() => _panel(
        child: Column(
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text('Водный баланс',
                      style: TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16)),
                ),
                Text('${(_water / 1000).toStringAsFixed(2)} / 2,50 л'),
              ],
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: (_water / 2500).clamp(0.0, 1.0),
              color: const Color(0xFF6FA8ED),
              backgroundColor: Colors.white12,
              minHeight: 7,
              borderRadius: BorderRadius.circular(6),
            ),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () => setState(() => _water += 250),
                icon: const Icon(Icons.add),
                label: const Text('250 мл'),
              ),
            ),
          ],
        ),
      );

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
                const Text('Грудь и трицепс',
                    style: TextStyle(
                        fontSize: 25, fontWeight: FontWeight.w800)),
                const Text('6 упражнений · 60 минут'),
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
          _nutritionSummary(),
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

  Widget _workouts() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _header('Тренировки', 'Твоя программа · День 1'),
          _panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Грудь и трицепс',
                    style: TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 18)),
                const SizedBox(height: 7),
                Text(_workoutStarted
                    ? 'Тренировка начата'
                    : 'Запланированная тренировка'),
                const SizedBox(height: 19),
                const Text('Жим штанги лёжа',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 13),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Подход'),
                    Text('Вес'),
                    Text('Повторы'),
                    Text('Готово'),
                  ],
                ),
                for (int i = 0; i < _sets.length; i++)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('${i + 1}'),
                      Text('${_sets[i].weight.toInt()} кг'),
                      Text('${_sets[i].reps}'),
                      Checkbox(
                        value: _sets[i].completed,
                        activeColor: _orange,
                        onChanged: (value) =>
                            setState(() => _sets[i].completed = value ?? false),
                      ),
                    ],
                  ),
                const SizedBox(height: 7),
                LinearProgressIndicator(
                  value: _sets.where((set) => set.completed).length /
                      _sets.length,
                  color: _orange,
                  backgroundColor: Colors.white12,
                  minHeight: 6,
                ),
              ],
            ),
          ),
          _panel(
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Следующие упражнения',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                SizedBox(height: 14),
                Text('Жим гантелей на наклонной скамье'),
                Divider(),
                Text('Разведение гантелей'),
                Divider(),
                Text('Разгибание рук на блоке'),
              ],
            ),
          ),
        ],
      );

  Widget _nutrition() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _header('Питание', 'Дневник питания на сегодня'),
          _nutritionSummary(),
          for (final meal in [
            ('Завтрак', 'Овсянка, яйца', 540),
            ('Обед', 'Курица, рис, овощи', 780),
            ('Перекус', 'Творог, банан', 320),
            ('Ужин', 'Салат', 200),
          ])
            _panel(
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(meal.$1),
                subtitle: Text(meal.$2),
                trailing: Text('${meal.$3} ккал',
                    style: const TextStyle(color: _orange)),
              ),
            ),
          _waterCard(),
        ],
      );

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

  Widget _profile() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _header('Профиль', 'Личные настройки и цели'),
          _panel(
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: _orange,
                  child: Text('S', style: TextStyle(fontSize: 26)),
                ),
                SizedBox(height: 15),
                Text('Спортсмен',
                    style:
                        TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                Text('Демонстрационный профиль'),
              ],
            ),
          ),
          _panel(
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Мои цели',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                SizedBox(height: 12),
                Text('Цель: набор мышечной массы'),
                Divider(),
                Text('Уровень: средний'),
                Divider(),
                Text('Тренировок в неделю: 4'),
              ],
            ),
          ),
          _panel(
            child: const Text(
              'Персональный ИИ-тренер будет добавлен '
              'после реализации основных функций.',
            ),
          ),
        ],
      );

  @override
  Widget build(BuildContext context) {
    final pages = [
      _dashboard(),
      _workouts(),
      _nutrition(),
      _progress(),
      _profile(),
      _music(),
    ];
    return Scaffold(
      appBar: AppBar(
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
            pages[_tab],
            const Padding(
              padding: EdgeInsets.all(14),
              child: Text(
                'Демо-версия: показатели не являются реальными данными.',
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
