import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MinshawiOfflineApp());
}

class MinshawiOfflineApp extends StatelessWidget {
  const MinshawiOfflineApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'تلاوات المنشاوي (بدون نت)',
      theme: ThemeData(
        primaryColor: const Color(0xFF0F4C3A),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0F4C3A),
          primary: const Color(0xFF0F4C3A),
          secondary: const Color(0xFFD4AF37),
        ),
        scaffoldBackgroundColor: const Color(0xFFF4F7F5),
        useMaterial3: true,
      ),
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: OfflineSurahScreen(),
      ),
    );
  }
}

class SurahItem {
  final int number;
  final String name;
  final String assetFile; // مثال: audio/001.mp3

  const SurahItem(this.number, this.name, this.assetFile);
}

class OfflineSurahScreen extends StatefulWidget {
  const OfflineSurahScreen({super.key});

  @override
  State<OfflineSurahScreen> createState() => _OfflineSurahScreenState();
}

class _OfflineSurahScreenState extends State<OfflineSurahScreen> {
  // أضف هنا فقط السور التي وضعت ملفاتها داخل assets/audio/
  static const List<SurahItem> _offlineSurahs = [
    SurahItem(1, 'الفاتحة', 'audio/001.mp3'),
    SurahItem(18, 'الكهف', 'audio/018.mp3'),
    SurahItem(36, 'يس', 'audio/036.mp3'),
    SurahItem(55, 'الرحمن', 'audio/055.mp3'),
    SurahItem(67, 'الملك', 'audio/067.mp3'),
    SurahItem(112, 'الإخلاص', 'audio/112.mp3'),
    SurahItem(113, 'الفلق', 'audio/113.mp3'),
    SurahItem(114, 'الناس', 'audio/114.mp3'),
  ];

  final AudioPlayer _player = AudioPlayer();
  SurahItem? _current;
  PlayerState _state = PlayerState.stopped;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  String? _error;

  @override
  void initState() {
    super.initState();
    _player.onPlayerStateChanged.listen((s) {
      if (mounted) setState(() => _state = s);
    });
    _player.onDurationChanged.listen((d) {
      if (mounted) setState(() => _duration = d);
    });
    _player.onPositionChanged.listen((p) {
      if (mounted) setState(() => _position = p);
    });
  }

  Future<void> _playItem(SurahItem item) async {
    setState(() {
      _current = item;
      _error = null;
    });
    try {
      await _player.stop();
      await _player.play(AssetSource(item.assetFile));
    } catch (_) {
      if (mounted) {
        setState(() {
          _error = 'الملف ${item.assetFile} غير موجود داخل assets/audio/';
        });
      }
    }
  }

  Future<void> _toggle() async {
    if (_current == null) return;
    if (_state == PlayerState.playing) {
      await _player.pause();
    } else {
      await _player.resume();
    }
  }

  String _fmt(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F4C3A),
        foregroundColor: Colors.white,
        centerTitle: true,
        title: const Text('المنشاوي مجود • بدون نت'),
      ),
      body: Column(
        children: [
          if (_error != null)
            Container(
              width: double.infinity,
              color: Colors.red.shade700,
              padding: const EdgeInsets.all(8),
              child: Text(
                _error!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 13),
              ),
            ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: _offlineSurahs.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, i) {
                final item = _offlineSurahs[i];
                final selected = _current?.number == item.number;
                final playing = selected && _state == PlayerState.playing;
                return Card(
                  color: selected ? const Color(0xFFE6F2EE) : Colors.white,
                  child: ListTile(
                    onTap: () => _playItem(item),
                    leading: CircleAvatar(
                      backgroundColor: const Color(0xFF0F4C3A),
                      foregroundColor: const Color(0xFFD4AF37),
                      child: Text('${item.number}'),
                    ),
                    title: Text(
                      'سورة ${item.name}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    trailing: Icon(
                      playing ? Icons.pause_circle_filled : Icons.play_circle_fill,
                      color: const Color(0xFF0F4C3A),
                      size: 32,
                    ),
                  ),
                );
              },
            ),
          ),
          if (_current != null) _buildBar(),
        ],
      ),
    );
  }

  Widget _buildBar() {
    final maxMs =
        _duration.inMilliseconds > 0 ? _duration.inMilliseconds.toDouble() : 1.0;
    final curMs = _position.inMilliseconds
        .clamp(0, _duration.inMilliseconds > 0 ? _duration.inMilliseconds : 0)
        .toDouble();

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
      color: const Color(0xFF0F4C3A),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'سورة ${_current!.name}',
                  style: const TextStyle(
                    color: Color(0xFFE7D38B),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                onPressed: _toggle,
                icon: Icon(
                  _state == PlayerState.playing
                      ? Icons.pause_circle_filled
                      : Icons.play_circle_filled,
                  color: Colors.white,
                  size: 34,
                ),
              ),
            ],
          ),
          Slider(
            value: curMs,
            max: maxMs,
            activeColor: const Color(0xFFD4AF37),
            onChanged: (v) => _player.seek(Duration(milliseconds: v.toInt())),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(_fmt(_position), style: const TextStyle(color: Colors.white70)),
              Text(_fmt(_duration), style: const TextStyle(color: Colors.white70)),
            ],
          ),
        ],
      ),
    );
  }
}