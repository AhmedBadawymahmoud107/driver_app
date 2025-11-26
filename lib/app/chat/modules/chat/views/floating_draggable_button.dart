import 'package:flutter/material.dart';

// استبدل هذا بالمسار الصحيح لملف شاشة المحادثات في مشروعك
import 'chat_list_screen.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Draggable Floating Icon Demo',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Home')),
      body: Stack(
        children: [
          const Center(child: Text('اسحب الايقونة او اضغط عليها للانتقال')),

          FloatingDraggableButton(
            initialOffset: const Offset(20, 200),
            onTapNavigate: (ctx) => Navigator.of(ctx).push(
              MaterialPageRoute(builder: (_) => const ChatListScreen()),
            ),
          ),
        ],
      ),
    );
  }
}

class FloatingDraggableButton extends StatefulWidget {
  final Offset? initialOffset;
  final void Function(BuildContext context) onTapNavigate;
  final double size;

  const FloatingDraggableButton({
    Key? key,
    required this.onTapNavigate,
    this.initialOffset,
    this.size = 60.0,
  }) : super(key: key);

  @override
  State<FloatingDraggableButton> createState() => _FloatingDraggableButtonState();
}

class _FloatingDraggableButtonState extends State<FloatingDraggableButton> {
  late Offset offset;

  @override
  void initState() {
    super.initState();
    offset = widget.initialOffset ?? const Offset(20, 200);
  }

  void _updateOffset(DragUpdateDetails details, Size screenSize) {
    final buttonSize = widget.size;
    double dx = offset.dx + details.delta.dx;
    double dy = offset.dy + details.delta.dy;

    dx = dx.clamp(0.0, screenSize.width - buttonSize);
    dy = dy.clamp(0.0, screenSize.height - buttonSize -
        MediaQuery.of(context).padding.top - kToolbarHeight);

    setState(() {
      offset = Offset(dx, dy);
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;

    return Positioned(
      left: offset.dx,
      top: offset.dy,
      child: GestureDetector(
        onPanUpdate: (details) => _updateOffset(details, screenSize),
        onTap: () => widget.onTapNavigate(context),
        child: Container(
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.blue,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: const Center(
            child: Icon(Icons.chat_bubble, color: Colors.white, size: 28),
          ),
        ),
      ),
    );
  }
}
