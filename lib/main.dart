import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_tflite_example/bbox.dart';
import 'package:flutter_tflite_example/yolo_detection.dart';
import 'package:image_picker/image_picker.dart';
import 'package:yolo_helper/yolo_helper.dart';
import 'package:image/image.dart' as img;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final model = YoloDetection();
  final picker = ImagePicker();
  List<DetectedObject>? detectedObjects;
  Uint8List? imageBytes;
  int? imageWidth;
  int? imageHeight;

  @override
  void initState() {
    super.initState();
    model.init();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      // floatingActionButton: FloatingActionButton(
      //   onPressed: () {
      //     // model.runInference();
      //   },
      // ),
      body: GestureDetector(
        onTap: () async {
          //추론하고 결과 리턴받는 로직
          final xFile = await picker.pickImage(source: ImageSource.gallery);

          /// xFile => 이미지 패키지의 image 객체로 변환
          /// xFile 를 바이트 데이터 형태로 변환
          // 사용자가 사진을 선택하지 않고 창을 닫아버릴 수 있으니 Null
          if (xFile != null) {
            final bytes = await xFile.readAsBytes();
            final image = img.decodeImage(bytes);
            final results = model.runInference(image!);

            imageHeight = image.height;
            imageWidth = image.width;

            setState(() {
              detectedObjects = results;
              imageBytes = bytes;
            });
          }
        },
        child: ListView(
          children: [
            if (imageBytes == null)
              Icon(
                Icons.file_open_outlined,
                size: 80,
              )
            else
              Stack(
                children: [
                  AspectRatio(
                      aspectRatio: imageWidth! / imageHeight!,
                      child: Image.memory(
                        imageBytes!,
                        fit: BoxFit.cover,
                      )),
                  if (detectedObjects != null)
                    ...detectedObjects!.map((e) {
                      return Bbox(
                        detectedObject: e,
                        imageWidth: imageWidth!,
                        imageHeight: imageHeight!,
                        label: model.label(e.labelIndex),
                      );
                    })
                ],
              ),
          ],
        ),
      ),
    );
  }
}
