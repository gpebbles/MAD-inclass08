import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';

void main() => runApp(const MyApp());

class MyApp extends StatefulWidget {
  const MyApp({super.key});
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  // Navigator key so dialogs have a valid context (fix for palette button)
  final GlobalKey<NavigatorState> _navKey = GlobalKey<NavigatorState>();

  ThemeMode _mode = ThemeMode.light;
  Color _textColor = Colors.blue;

  void _toggleTheme() {
    setState(() {
      _mode = _mode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    });
  }

  // Color picker dialog using the navigatorKey context
  void _pickColor() async {
    Color temp = _textColor;
    final ctx = _navKey.currentContext!;
    await showDialog(
      context: ctx,
      builder: (dCtx) => AlertDialog(
        title: const Text('Pick text color'),
        content: SingleChildScrollView(
          child: ColorPicker(
            pickerColor: temp,
            onColorChanged: (c) => temp = c,
            enableAlpha: false,
            labelTypes: const [],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dCtx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() => _textColor = temp);
              Navigator.pop(dCtx);
            },
            child: const Text('Apply'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: _navKey, // <- important for the dialog
      title: 'Fading Text Animation',
      themeMode: _mode,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.blue,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.blue,
        brightness: Brightness.dark,
      ),
      home: _Home(
        isDark: _mode == ThemeMode.dark,
        textColor: _textColor,
        onToggleTheme: _toggleTheme,
        onPickColor: _pickColor,
      ),
    );
  }
}

class _Home extends StatefulWidget {
  const _Home({
    required this.isDark,
    required this.textColor,
    required this.onToggleTheme,
    required this.onPickColor,
  });

  final bool isDark;
  final Color textColor;
  final VoidCallback onToggleTheme;
  final VoidCallback onPickColor;

  @override
  State<_Home> createState() => _HomeState();
}

class _HomeState extends State<_Home> {
  final PageController _pageController = PageController();
  bool _showFrame = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Fading Text Animation'),
        actions: [
          IconButton(
            tooltip: 'Pick text color',
            onPressed: widget.onPickColor,
            icon: const Icon(Icons.palette_outlined),
          ),
          IconButton(
            tooltip: widget.isDark ? 'Switch to Day' : 'Switch to Night',
            onPressed: widget.onToggleTheme,
            icon: Icon(widget.isDark ? Icons.wb_sunny_outlined : Icons.nightlight_round),
          ),
        ],
      ),
      body: PageView(
        controller: _pageController,
        children: [
          FadingTextPage(
            label: 'Screen 1 • 1s fade',
            duration: const Duration(seconds: 1),
            curve: Curves.easeInOut,
            textColor: widget.textColor,
            showFrame: _showFrame,
            onToggleFrame: (v) => setState(() => _showFrame = v),
          ),
          FadingTextPage(
            label: 'Screen 2 • 3s fade',
            duration: const Duration(seconds: 3),
            curve: Curves.easeInOutCubic,
            textColor: widget.textColor,
            showFrame: _showFrame,
            onToggleFrame: (v) => setState(() => _showFrame = v),
          ),
        ],
      ),
    );
  }
}

class FadingTextPage extends StatefulWidget {
  const FadingTextPage({
    super.key,
    required this.label,
    required this.duration,
    required this.curve,
    required this.textColor,
    required this.showFrame,
    required this.onToggleFrame,
  });

  final String label;
  final Duration duration;
  final Curve curve;
  final Color textColor;
  final bool showFrame;
  final ValueChanged<bool> onToggleFrame;

  @override
  State<FadingTextPage> createState() => _FadingTextPageState();
}

class _FadingTextPageState extends State<FadingTextPage> {
  bool _visible = true;

  void _toggle() => setState(() => _visible = !_visible);

  @override
  Widget build(BuildContext context) {
    final BoxDecoration? border = widget.showFrame
        ? BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(width: 3),
          )
        : null;

    return GestureDetector(
      onTap: _toggle, // tap anywhere to toggle fade
      child: Stack(
        children: [
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedOpacity(
                  opacity: _visible ? 1.0 : 0.0,
                  duration: widget.duration,
                  curve: widget.curve,
                  child: Text(
                    'Hello, Flutter!',
                    style: TextStyle(fontSize: 28, color: widget.textColor),
                  ),
                ),
                const SizedBox(height: 24),
                // Rounded-corner image area; frame toggled via switch below.
                Container(
                  decoration: border,
                  padding: widget.showFrame ? const EdgeInsets.all(8) : EdgeInsets.zero,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: const SizedBox(
                      width: 140,
                      height: 140,
                      child: ColoredBox(
                        color: Colors.black12,
                        child: Center(child: FlutterLogo(size: 96)),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  title: const Text('Show Frame'),
                  value: widget.showFrame,
                  onChanged: widget.onToggleFrame,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                ),
                const SizedBox(height: 8),
                Text(widget.label),
              ],
            ),
          ),
          Positioned(
            right: 16,
            bottom: 16,
            child: FloatingActionButton(
              onPressed: _toggle,
              tooltip: 'Play / Pause',
              child: const Icon(Icons.play_arrow),
            ),
          ),
        ],
      ),
    );
  }
}