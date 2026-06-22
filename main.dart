import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// ==========================================================================
// STATE MANAGEMENT & MODELS
// ==========================================================================
class SubjectModel {
  final String id;
  final String name;
  final Color color;
  final Duration totalStudyTime;

  SubjectModel({
    required this.id,
    required this.name,
    required this.color,
    this.totalStudyTime = Duration.zero,
  });

  SubjectModel copyWith({String? name, Color? color, Duration? totalStudyTime}) {
    return SubjectModel(
      id: this.id,
      name: name ?? this.name,
      color: color ?? this.color,
      totalStudyTime: totalStudyTime ?? this.totalStudyTime,
    );
  }
}

class StudyProvider with ChangeNotifier {
  final List<SubjectModel> _subjects = [
    SubjectModel(id: '1', name: 'Language', color: Colors.blue, totalStudyTime: const Duration(hours: 5)),
    SubjectModel(id: '2', name: 'Math', color: const Color(0xFF66BB6A), totalStudyTime: const Duration(hours: 4)),
    SubjectModel(id: '3', name: 'History', color: const Color(0xFF9CCC65), totalStudyTime: const Duration(hours: 2)),
    SubjectModel(id: '4', name: 'Science', color: const Color(0xFFFFEE58), totalStudyTime: const Duration(hours: 1)),
    SubjectModel(id: '5', name: 'Art', color: Colors.orange, totalStudyTime: Duration.zero),
    SubjectModel(id: '6', name: 'Other', color: Colors.pink, totalStudyTime: Duration.zero),
  ];

  List<SubjectModel> get subjects => [..._subjects];

  void addStudyTime(String id, Duration time) {
    final index = _subjects.indexWhere((sub) => sub.id == id);
    if (index >= 0) {
      _subjects[index] = _subjects[index].copyWith(
        totalStudyTime: _subjects[index].totalStudyTime + time,
      );
      notifyListeners();
    }
  }
}

// ==========================================================================
// MAIN ENTRY POINT
// ==========================================================================
void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => StudyProvider(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Study Focus App',
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFF5F7FB),
        fontFamily: 'Roboto',
      ),
      home: const RootShell(),
    );
  }
}

class RootShell extends StatefulWidget {
  const RootShell({Key? key}) : super(key: key);

  @override
  _RootShellState createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const SubjectListScreen(),
    const SocialFeedScreen(),
    const MyPageScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.access_time_filled), label: 'Timer'),
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'My Page'),
        ],
      ),
    );
  }
}

// ==========================================================================
// TIMER SCREEN
// ==========================================================================
class SubjectListScreen extends StatelessWidget {
  const SubjectListScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final subjects = Provider.of<StudyProvider>(context).subjects;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Timer', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black, fontSize: 24)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(icon: const Icon(Icons.menu, color: Colors.black), onPressed: () {}),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: subjects.length,
              itemBuilder: (context, index) {
                final subject = subjects[index];
                final hours = subject.totalStudyTime.inHours;
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8, offset: const Offset(0, 2))],
                  ),
                  child: ListTile(
                    leading: Container(
                      width: 35,
                      height: 35,
                      decoration: BoxDecoration(color: subject.color, borderRadius: BorderRadius.circular(8)),
                      child: const Icon(Icons.more_horiz, color: Colors.white),
                    ),
                    title: Text(subject.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                    trailing: Text(hours > 0 ? '${hours}h total' : '--', style: TextStyle(color: Colors.blue.shade400, fontWeight: FontWeight.w500)),
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => TimerDialScreen(subject: subject)));
                    },
                  ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Row(
              children: const [
                Icon(Icons.people, color: Colors.grey),
                SizedBox(width: 8),
                Text('Members in studying', style: TextStyle(color: Colors.grey)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ==========================================================================
// INTUITIVE DIAL TIMER SCREEN
// ==========================================================================
class TimerDialScreen extends StatefulWidget {
  final SubjectModel subject;
  const TimerDialScreen({Key? key, required this.subject}) : super(key: key);

  @override
  _TimerDialScreenState createState() => _TimerDialScreenState();
}

class _TimerDialScreenState extends State<TimerDialScreen> {
  Timer? _timer;
  int _secondsElapsed = 780; // 13:00 মিনিট ডিফল্ট সেট করা ইমেজ অনুযায়ী
  bool _isRunning = false;

  void _toggleTimer() {
    if (_isRunning) {
      _timer?.cancel();
      setState(() => _isRunning = false);
    } else {
      setState(() => _isRunning = true);
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        setState(() {
          if (_secondsElapsed > 0) _secondsElapsed--;
        });
      });
    }
  }

  String _formatDuration(int totalSeconds) {
    int minutes = totalSeconds ~/ 60;
    int seconds = totalSeconds % 60;
    return "${minutes.toString().padLeft(2, "0")}:${seconds.toString().padLeft(2, "0")}";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF76D1FF),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(widget.subject.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Center(
            child: Container(
              width: 260,
              height: 260,
              decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 240,
                    height: 240,
                    child: CircularProgressIndicator(
                      value: _secondsElapsed / 3600,
                      strokeWidth: 6,
                      backgroundColor: Colors.grey.shade100,
                      valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF76D1FF)),
                    ),
                  ),
                  Text(_formatDuration(_secondsElapsed), style: const TextStyle(fontSize: 42, fontWeight: FontWeight.bold, color: Colors.black)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 60),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildActionButton(Icons.wb_sunny_outlined, 'Brightness'),
              GestureDetector(
                onTap: _toggleTimer,
                child: Container(
                  width: 70,
                  height: 70,
                  decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                  child: Icon(_isRunning ? Icons.pause : Icons.play_arrow, size: 35, color: Colors.black),
                ),
              ),
              _buildActionButton(Icons.check, 'Done', onTap: () {
                _timer?.cancel();
                Navigator.pop(context);
              }),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildActionButton(IconData icon, String label, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), shape: BoxShape.circle),
            child: Icon(icon, color: Colors.white),
          ),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(color: Colors.white, fontSize: 12)),
        ],
      ),
    );
  }
}

// ==========================================================================
// HOME / SOCIAL FEED SCREEN
// ==========================================================================
class SocialFeedScreen extends StatelessWidget {
  const SocialFeedScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Home', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black, fontSize: 24)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(icon: const Icon(Icons.person_add_alt, color: Colors.black), onPressed: () {}),
          IconButton(icon: const Icon(Icons.menu, color: Colors.black), onPressed: () {}),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Center(
            child: Text("Today's activity\n2h 2min", textAlign: CenterTextAlignment.center, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black54)),
          ),
          const SizedBox(height: 20),
          _buildUserCard('May', 'Studying', 'Maybe I like math a little bit... 🎲', {'Math': '50min', 'History': '13min', 'English': '3min'}),
          const SizedBox(height: 16),
          _buildUserCard('Ash', 'Studying', 'I\'m studying for the next test', {'Science': '32min', 'History': '12min'}),
        ],
      ),
    );
  }

  Widget _buildUserCard(String name, String status, String message, Map<String, String> tasks) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(backgroundColor: Colors.amber, child: Icon(Icons.person, color: Colors.white)),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(color: Colors.pink, borderRadius: BorderRadius.circular(10)),
                    child: Text(status, style: const TextStyle(color: Colors.white, fontSize: 10)),
                  ),
                ],
              )
            ],
          ),
          const SizedBox(height: 10),
          Text(message, style: const TextStyle(fontStyle: FontStyle.italic, color: Colors.black87)),
          const Divider(),
          ...tasks.entries.map((e) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [Text(e.key), Text(e.value)],
            ),
          )).toList(),
        ],
      ),
    );
  }
}

// ==========================================================================
// MY PAGE SCREEN
// ==========================================================================
class MyPageScreen extends StatelessWidget {
  const MyPageScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My page', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [IconButton(icon: const Icon(Icons.menu, color: Colors.black), onPressed: () {})],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
              child: Row(
                children: [
                  const CircleAvatar(radius: 30, backgroundColor: Colors.blue, child: Icon(Icons.person, size: 40, color: Colors.white)),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text('Abdullah', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                      SizedBox(height: 4),
                      Text('Study goals', style: TextStyle(color: Colors.grey, fontSize: 12)),
                    ],
                  )
                ],
              ),
            ),
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text('To-Do List (0)', style: TextStyle(fontWeight: FontWeight.bold)),
                  SizedBox(height: 20),
                  Center(child: Text('Let\'s make another record today!', style: TextStyle(color: Colors.grey))),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}
