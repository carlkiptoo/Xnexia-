import 'dart:ffi' as ffi;
import 'package:flutter/material.dart';

typedef AddFunc = ffi.Int32 Function(ffi.Int32, ffi.Int32);
typedef Add = int Function(int, int);

void main() {
  runApp(const SnakeApp());
}

class SnakeApp extends StatefulWidget {
  const SnakeApp({super.key});

  @override
  State<SnakeApp> createState() => _SnakeAppState();
}

class _SnakeAppState extends State<SnakeApp> {
  late Add addNumbers;
  int result = 0;

  @override
  void initState() {
    super.initState();
    final dylib = ffi.DynamicLibrary.open("libsnake_engine.so");
    addNumbers =
        dylib.lookup<ffi.NativeFunction<AddFunc>>("add_numbers").asFunction();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text("Snake FFi Demo")),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text("Result from C: $result", style: const TextStyle(fontSize: 24)),
              const SizedBox(height: 20),
              ElevatedButton(
                  onPressed: () {
                    setState(() {
                      result = addNumbers(5, 7);
                    });
                  },
                child: const Text("Call C Func"),
                  )
            ],
          )
        )
      )
    );
  }
}