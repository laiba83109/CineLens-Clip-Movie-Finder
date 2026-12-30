enum InputType { image, video, url }

class ResponseModel {
  bool? success;
  String? message;
  Data? data;

  ResponseModel({this.success, this.message, this.data});

  ResponseModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    message = json['message'];
    data = json['data'] != null ? new Data.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['success'] = this.success;
    data['message'] = this.message;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class ResponseModel2 {
  final String imageUrl;
  final List<String> predictions;

  ResponseModel2({required this.imageUrl, required this.predictions});

  factory ResponseModel2.fromJson(Map<String, dynamic> json) {
    final predictionsRaw = json['predictions'] as List<dynamic>? ?? [];
    final List<String> predictions = predictionsRaw.map((e) => e.toString()).toList();

    return ResponseModel2(
      imageUrl: json['image_url'] ?? '',
      predictions: predictions,
    );
  }
}

class ResponseModel3 {
  final List<String> imageUrls;
  final List<String> predictions;

  ResponseModel3({
    required this.imageUrls,
    required this.predictions,
  });

  factory ResponseModel3.fromJson(Map<String, dynamic> json) {
    final imageUrlsRaw = json['image_urls'] as List<dynamic>? ?? [];
    final imageUrls = imageUrlsRaw.map((e) => e.toString()).toList();

    final predictionsRaw = json['predictions'] as List<dynamic>? ?? [];
    final List<String> predictions = predictionsRaw.map((e) => e.toString()).toList();

    return ResponseModel3(
      imageUrls: imageUrls,
      predictions: predictions,
    );
  }
}

class Data {
  String? similarUrl;
  String? resultText;

  Data({this.similarUrl, this.resultText});

  Data.fromJson(Map<String, dynamic> json) {
    similarUrl = json['similarUrl'];
    resultText = json['resultText'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['similarUrl'] = this.similarUrl;
    data['resultText'] = this.resultText;
    return data;
  }
}
