import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:kanji/Services/arrow_painter.dart';
import 'package:kanji/Services/kanji_parser.dart';
import 'package:kanji/Services/user_drawing_canvas.dart';


void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        // This is the theme of your application.
        //
        // TRY THIS: Try running your application with "flutter run". You'll see
        // the application has a purple toolbar. Then, without quitting the app,
        // try changing the seedColor in the colorScheme below to Colors.green
        // and then invoke "hot reload" (save your changes or press the "hot
        // reload" button in a Flutter-supported IDE, or press "r" if you used
        // the command line to start the app).
        //
        // Notice that the counter didn't reset back to zero; the application
        // state is not lost during the reload. To reset the state, use hot
        // restart instead.
        //
        // This works for code too, not just values: Most code changes can be
        // tested with just a hot reload.
        colorScheme: .fromSeed(seedColor: Colors.black),
      ),
      home: const MyHomePage(title: 'Kanji Demo'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  // This widget is the home page of your application. It is stateful, meaning
  // that it has a State object (defined below) that contains fields that affect
  // how it looks.

  // This class is the configuration for the state. It holds the values (in this
  // case the title) provided by the parent (in this case the App widget) and
  // used by the build method of the State. Fields in a Widget subclass are
  // always marked "final".

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class DrawingBoard extends StatelessWidget {
final Size size;
  final List<Offset?> points;
  final GestureDragStartCallback onPanStart;
  final GestureDragUpdateCallback onPanUpdate;
  final GestureDragEndCallback onPanEnd;

  const DrawingBoard({
    super.key, 
    required this.size,
    required this.points,
    required this.onPanStart,
    required this.onPanUpdate,
    required this.onPanEnd,
  });

 @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onPanStart: onPanStart,
      onPanUpdate: onPanUpdate,
      onPanEnd: onPanEnd,
      child: Container(
        width: size.width,
        height: size.height,
        color: Colors.white, 
        child: ClipRect(
          child: CustomPaint(
            painter: UserDrawingCanvas(points: points),
          ),
        ),
      ),
    );
  }

}


class _MyHomePageState extends State<MyHomePage> with SingleTickerProviderStateMixin {
  final KanjiParser _parser = KanjiParser();
  List<String> _strokes = [];
  
  double _svgWidth = 1024.0;
  double _svgHeight = 1024.0;
  List<Offset?> _points = [];

  int _strokeNum = 0;

  // 2. Define the animation variables
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    
    // 3. Initialize the controller (set to 1 second to match AnimCJK)
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    );
    
    _animation = Tween<double>(begin: 0.0, end: 1.0).animate(_animationController)
      ..addListener(() {
        // Triggers a rebuild every frame so the CustomPaint updates
        setState(() {}); 
      });

    _loadKanjiData();
    _playAnimation();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  // 4. Create a function to trigger the playback
  void _playAnimation() {
    _animationController.repeat();
  }
  
  void _clearBoard() {
    setState(() {
      _points.clear();
    });
  }

  Future<void> _loadKanjiData() async {
    final data = await _parser.loadAndParseKanji();

    setState(() {
      _strokes = data.strokes;
      _svgWidth = data.width;
      _svgHeight = data.height;
    });
  }

  void _incrementCounter() {
    setState(() {
      // This call to setState tells the Flutter framework that something has
      // changed in this State, which causes it to rerun the build method below
      // so that the display can reflect the updated values. If we changed
      // _counter without calling setState(), then the build method would not be
      // called again, and so nothing would appear to happen.
      _strokes.length;
      _strokeNum = (_strokeNum + 1) % _strokes.length;
    });
  }

  @override
Widget build(BuildContext context) {
    return Focus(
      autofocus: true,
      onKeyEvent: (FocusNode node, KeyEvent event) {
        // Only trigger on the physical press down, not the release
        if (event is KeyDownEvent) {
          
          // Check for a specific key
          if (event.logicalKey == LogicalKeyboardKey.space) {
            _incrementCounter();
            return KeyEventResult.handled; // Tells Flutter you consumed the event
          }
          
          // Example: Check for Enter key to validate stroke
          if (event.logicalKey == LogicalKeyboardKey.enter) {
            // _onStrokeComplete();
            return KeyEventResult.handled;
          }
        }
        return KeyEventResult.ignored; // Let other widgets handle it if not matched
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Theme.of(context).colorScheme.inversePrimary,
          title: Text(widget.title),
          centerTitle: true,
        ),
        body: Center(
        // Center is a layout widget. It takes a single child and positions it
        // in the middle of the parent.
        child: Column(
          // Column is also a layout widget. It takes a list of children and
          // arranges them vertically. By default, it sizes itself to fit its
          // children horizontally, and tries to be as tall as its parent.
          //
          // Column has various properties to control how it sizes itself and
          // how it positions its children. Here we use mainAxisAlignment to
          // center the children vertically; the main axis here is the vertical
          // axis because Columns are vertical (the cross axis would be
          // horizontal).
          //
          // TRY THIS: Invoke "debug painting" (choose the "Toggle Debug Paint"
          // action in the IDE, or press "p" in the console), to see the
          // wireframe for each widget.
          mainAxisAlignment: .start,
          children: [
            const Text('Pratique た',
              style: TextStyle(
              fontSize: 40.0, // Increase or decrease this number
            ),),
            const SizedBox(height: 20),

          Stack(
            alignment: Alignment.center,
            children: [
              SvgPicture.asset(
                'assets/Kana/12383.svg',
                height: 200.0, 
                width: 200.0,
                colorFilter: const ColorFilter.mode(
                  Colors.grey,
                  BlendMode.srcIn,
                ),
              ),
              CustomPaint(
                size: const Size(200.0, 200.0),
                painter: ArrowPainter(
                  originalSvgWidth: _svgWidth,
                  originalSvgHeight: _svgHeight,
                  // Draws the first stroke of the Kanji. Change to [1] or [2] for others.
                  pathData: _strokes.isNotEmpty ? _strokes[_strokeNum] : "", 
                  animationValue: _animation.value,
                ),
              ),



            ],
          ),

          Column(
            mainAxisAlignment: .center,
            children: [
              DrawingBoard(
                size: const Size(300.0, 300.0),
                points: _points,
                onPanStart: (details) => setState(() => _points.add(details.localPosition)),
                onPanUpdate: (details) => setState(() => _points.add(details.localPosition)),
                onPanEnd: (details) => setState(() => _points.add(null)),
              ),
            ],)

          
            // Text(
            //   '$_counter',
            //   style: Theme.of(context).textTheme.headlineMedium,
            // ),
          ],
        ),
      ),
      floatingActionButton: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton(
            onPressed: _clearBoard,
            tooltip: 'Clear Drawing',
            heroTag: 'clearBtn', 
            child: const Icon(Icons.delete),
          ),

          const SizedBox(width: 16), // Adds spacing between the buttons
          FloatingActionButton(
            onPressed: _incrementCounter,
            tooltip: 'Next Stroke',
            heroTag: 'nextBtn', 
            child: const Icon(Icons.arrow_forward),
          ),
        ],

      ),

      )
    );
  }
}
