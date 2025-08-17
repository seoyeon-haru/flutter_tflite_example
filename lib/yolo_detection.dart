// TFLITE 이용 => 이미지 추론하는 기능 작성
import 'package:flutter/services.dart';
import 'package:image/image.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:yolo_helper/yolo_helper.dart';

class YoloDetection {
  // 추가한 labels.txt 파일의 내용을 리스트에 담아줌
  // null 일 수도 있으니 Nullable 형태
  List<String>? _labels;
  String label(int index) => _labels![index];

  /// interpreter 객체가 TFLITE에서 제공해주는 클래스
  // 모델을 로드하고 추론을 할 수 있게 해주는 클래스
  Interpreter? _interpreter;

  /// 외부에서 클래스 사용할 때 클래스에 init 메서드 호출여부 확인할 수 있게 함수 만들어줌
  bool get isInit => _interpreter != null && _labels != null;

  Future<void> init() async {
    /// 이 함수 이용하면 assets 에 있는 모델 로드에서 Interpreter 객체를 리턴해줌
    _interpreter = await Interpreter.fromAsset('assets/yolov8.tflite');

    /// assets 폴더로 접근을 해서 문자열로 불러와줌
    final labelStrings = await rootBundle.loadString('assets/labels.txt');
    // 문자열로 불러온 파일 개행되어 있는 단위로 나눠서 배열에 담아줌
    _labels = labelStrings.split('\n');
  }

  // 추론하는 함수
  // 화면에서 image_picker 선택해서 함수 실행할 때 이미지 객체로 바꿔서 넘겨주게 구현!
  // 그래야 사이즈 변환하기 편함
  List<DetectedObject> runInference(Image image) {
    if (!isInit) {
      throw Exception('The model must be initialized');
    }
    // 1. 이미지 640 X 640 변환
    final resizedImage = copyResize(image, width: 640, height: 640);

    // 2. 이미지 픽셀 정규화
    final imageNormalized = List.generate(
      640,
      (y) => List.generate(
        640,
        (x) {
          final pixel = resizedImage.getPixel(x, y);
          return [pixel.rNormalized, pixel.gNormalized, pixel.bNormalized];
        },
      ),
    );
    final output = [
      List<List<double>>.filled(
        84,
        List<double>.filled(8400, 0),
      )
    ];

    /// output 은 딥러닝 모델에서 예측 결과 담는 데이터 구조를 의미함
    /// run 함수가 실행되면 output 의 값들이 채워짐
    _interpreter!.run([imageNormalized], output);
   return YoloHelper.parse(
      output[0],
      image.width,
      image.height,
    );
  }
}
