import 'dart:math';

import 'package:flutter/material.dart';
import 'package:yolo_helper/yolo_helper.dart';

class Bbox extends StatelessWidget {
  Bbox({
    required this.detectedObject,
    required this.imageWidth,
    required this.imageHeight,
    required this.label,
  });
  final DetectedObject detectedObject;
  final int imageWidth;
  final int imageHeight;
  final String label;
  @override
  Widget build(BuildContext context) {
    // 원본 이미지 좌표 기준으로 이미지가 배치되고 있는 Stack 내에서 위치를 계산해주기 위해서
    final deviceWidth = MediaQuery.sizeOf(context).width;
    // 원본 이미지 내에서 위치를 Stack 내 위치로 바꿔주기 위해서
    final resizeFactor = deviceWidth / imageWidth;
    // 객체를 감싸고 있는 박스의 중간 좌표
    final resizedX = detectedObject.x * resizeFactor;
    final resizedY = detectedObject.y * resizeFactor;
    // 박스의 크기
    final resizedW = detectedObject.width * resizeFactor;
    final resizedH = detectedObject.height * resizeFactor;

    final random = Random();

    return Positioned(
      left: resizedX - resizedW / 2,
      top: resizedY - resizedH / 2,
      child: Container(
        width: resizedW,
        height: resizedH,
        decoration: BoxDecoration(
            border: Border.all(
                color: Color(
                  0xFF000000 + random.nextInt(0xFFFFFF),
                ),
                width: 3)),
        child: Text(
          label,
          style: TextStyle(
            color: Colors.red,
            fontWeight: FontWeight.bold,
            fontSize: 11,
          ),
        ),
      ),
    );
  }
}
