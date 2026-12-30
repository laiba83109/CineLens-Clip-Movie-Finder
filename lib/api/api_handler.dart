import 'dart:convert';
import 'dart:developer';
import 'package:dio/dio.dart' as dio;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:movie_finder/constants/constants.dart';
import 'package:movie_finder/models/apps_model.dart';
import 'package:movie_finder/models/details_model.dart';
import 'package:movie_finder/models/movie_details_model.dart';
import 'package:movie_finder/models/recomended_results_model.dart';
import 'package:movie_finder/models/search_result_model.dart';
import 'package:movie_finder/models/video_result_model.dart';
import 'package:http_parser/http_parser.dart';

enum VideoInputType { file, url }

class APIHandler with ChangeNotifier {
  ResponseModel? detailsModel;
  ResponseModel2? detailsModel2;
  ResponseModel3? detailsModel3;
  List<ResponseModel>? detailModels;

  List<String> relatedMovies = [];
  bool isLoading = false;
  int selectionIndex = 0;
  final dio.Dio _dio = dio.Dio();

  List<SearchResult> smartPredictions = [];
  String predictionMessage = "";

  Future<void> calculateSmartPredictions(List<String> predictions) async {
    smartPredictions = [];
    if (predictions.isEmpty) return;

    Set<String> uniquePredictions = predictions.toSet();

    if (uniquePredictions.length >= 2) {
      predictionMessage = "movie_might_be_one";
    } else {
      predictionMessage = "this_might_be_movie";
    }

    for (String prediction in uniquePredictions) {
      String movieQuery = prediction
          .replaceAll(RegExp(r'\(\d{4}\)'), '')
          .trim();
      var results = await getMovieDetailsByName1(movieQuery);
      if (results != null && results.isNotEmpty) {
        smartPredictions.add(results[0]);
      }
      if (smartPredictions.length >= 3) break;
    }
    notifyListeners();
  }

  void updateSelectionIndex(int ind) {
    selectionIndex = ind;
  }

  /// ✅ Process Image
  Future<void> getMovieDetails(String imagePath, BuildContext context) async {
    const String url = 'http://moviefinder.iqrasity.org/process_image';
    isLoading = true;
    notifyListeners();
    detailsModel = null;

    final request = http.MultipartRequest('POST', Uri.parse(url));
    request.files.add(
      await http.MultipartFile.fromPath(
        'file', // ✅ Change to correct key name if API expects something else
        imagePath,
        contentType: MediaType('image', 'jpeg'), // ✅ Explicit MIME type
      ),
    );

    // ❌ No manual Content-Type header here

    try {
      relatedMovies = [];
      final response = await request.send();
      final responseData = await response.stream.bytesToString();
      log("Image API Response: $responseData");

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = json.decode(responseData);

        /// ✅ Check if API returned an error
        if (jsonResponse.containsKey('error')) {
          log("Server Error: ${jsonResponse['error']}");
          serverMessage = jsonResponse['error'];
          isLoading = false;
          notifyListeners();
          return; // Stop further processing
        }

        /// ✅ Safe parsing if no error
        final List<dynamic> predictionsRaw = jsonResponse['predictions'] ?? [];
        final List<String> predictions = predictionsRaw
            .map((e) => e.toString())
            .toList();

        debugPrint("Image response predictions count: ${predictions.length}");
        detailsModel2 = ResponseModel2(
          imageUrl: jsonResponse['image_url'],
          predictions: predictions,
        );

        calculateSmartPredictions(predictions);

        isLoading = false;
        notifyListeners();
      } else {
        log("Error Response: ${response.statusCode}");
        serverMessage = 'Something went wrong. Please try again later!';
        isLoading = false;
        notifyListeners();
      }
    } catch (error) {
      _showSnackbar('Server is Currently Busy');
      serverMessage = 'Error occurred. Please try again!';
      log('Error: $error');
      isLoading = false;
      notifyListeners();
    }
  }

  /// ✅ Process Video
  Future<void> processVideo(
    String input,
    BuildContext context,
    VideoInputType type,
  ) async {
    log("get movie details for video called with type $type");
    String url = type == VideoInputType.file
        ? 'http://moviefinder.iqrasity.org/process_video'
        : "http://moviefinder.iqrasity.org/process_video_from_url";
    isLoading = true;
    notifyListeners();
    detailsModel3 = null;
    isVideoResultSuccess = false;

    try {
      dio.Response response;

      if (type == VideoInputType.file) {
        dio.FormData formData = dio.FormData.fromMap({
          'file': await dio.MultipartFile.fromFile(
            input,
            filename: input.split('/').last,
            contentType: MediaType('video', 'mp4'),
          ),
        });

        response = await _dio.post(
          url,
          data: formData,
          options: dio.Options(headers: {'Accept': 'application/json'}),
          onSendProgress: (count, total) {
            final progress = (count / total * 100).toStringAsFixed(0);
            debugPrint("Upload Progress: $progress%");
          },
        );
      } else {
        dio.FormData formData = dio.FormData.fromMap({
          'video_url': input, // ✅ Matches Postman
        });

        response = await _dio.post(
          url,
          data: formData,
          options: dio.Options(
            headers: {
              'Accept': 'application/json',
              'Content-Type': 'multipart/form-data', // ✅ Explicit
            },
          ),
        );
      }

      log("Video API Response: ${response.data}");

      if (response.statusCode == 200) {
        isLoading = false;
        isVideoResultSuccess = true;
        notifyListeners();

        Map<String, dynamic> jsonResponse;
        if (response.data is String) {
          jsonResponse = json.decode(response.data);
        } else {
          jsonResponse = Map<String, dynamic>.from(response.data);
        }
        final List<dynamic> predictionsRaw = jsonResponse['predictions'] ?? [];
        final List<String> predictions = predictionsRaw
            .map((e) => e.toString())
            .toList();

        debugPrint("Video response predictions count: ${predictions.length}");
        detailsModel3 = ResponseModel3(
          imageUrls: List<String>.from(jsonResponse['image_urls'] ?? []),
          predictions: predictions,
        );

        calculateSmartPredictions(predictions);

        notifyListeners();
      } else {
        log("Error Response: ${response.statusCode}");
        serverMessage = 'Something went wrong. Please try again later!';
        isLoading = false;
        notifyListeners();
      }
    } catch (error) {
      _showSnackbar('Server is Currently Busy');
      serverMessage = 'Error occurred. Please try again!';
      log('Error in processVideo: ${error.toString()}');
      if (error is dio.DioError) {
        log('Dio Error Details: ${error.response?.data}');
      }
      isLoading = false;
      isVideoResultSuccess = false;
      notifyListeners();
    }
  }

  turnOffLoading() {
    isLoading = false;
    notifyListeners();
  }

  findedTextDialog(List texts, BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('select_result'.tr),
          content: StatefulBuilder(
            builder: (context, setState) {
              return Wrap(
                children: [
                  for (int i = 0; i < texts.length; i++) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8.0,
                        vertical: 4,
                      ),
                      child: InkWell(
                        onTap: () {
                          if (relatedMovies.contains(texts[i])) {
                            relatedMovies.remove(texts[i]);
                          } else {
                            relatedMovies.add(texts[i]);
                          }
                          setState(() {});
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey),
                            borderRadius: BorderRadius.circular(12),
                            color: relatedMovies.contains(texts[i])
                                ? Colors.orange
                                : Colors.transparent,
                          ),
                          child: Text(texts[i]),
                        ),
                      ),
                    ),
                  ],
                ],
              );
            },
          ),
          actions: [
            MaterialButton(
              textColor: Colors.orange,
              onPressed: () {
                Get.back();
                Get.back();
              },
              child: Text('Cancel'.tr),
            ),
            MaterialButton(
              textColor: Colors.orange,
              onPressed: () {
                Get.back();
                isLoading = false;
                notifyListeners();
              },
              child: Text('accept'.tr),
            ),
          ],
        );
      },
    );
  }

  void getServerMessageFromHtml(String htmlResponse) {
    final titleStartIndex = htmlResponse.indexOf('<title>') + '<title>'.length;
    final titleEndIndex = htmlResponse.indexOf('</title>', titleStartIndex);
    final exceptionTitle = htmlResponse.substring(
      titleStartIndex,
      titleEndIndex,
    );

    if (exceptionTitle.contains('Message: no such element:') ||
        exceptionTitle.contains('Unable to locate element:') ||
        exceptionTitle.contains(
          'selenium.common.exceptions.NoSuchElementException: Message: no such element: Unable to locate element:',
        )) {
      serverMessage = 'Movie not Found!';
      log('Movie not Found!');
    } else {
      serverMessage = '  All Servers are busy\nPlease try again later!';
      log('  All Servers are busy\nPlease try again later!');
    }
  }

  bool isVideoResultSuccess = false;

  // ✅ Other methods remain unchanged
  Future getapps() async {
    if (apps.isNotEmpty) return;

    try {
      var response = await http.get(Uri.parse(adurllink));
      print("RESPONSE START >>>>");
      print(response.body);
      print("RESPONSE END <<<<");

      if (response.statusCode == 200) {
        log('Raw response: ${response.body}');

        final decodedData = jsonDecode(response.body);

        if (decodedData is List) {
          for (var data in decodedData) {
            apps.add(AppsModel.fromJson(data));
          }
          debugPrint("Try more apps are ${apps}");
          notifyListeners();
        } else {
          log(
            "Unexpected JSON structure: expected a List but got ${decodedData.runtimeType}",
          );
        }
      } else {
        log(
          'Request failed: ${response.statusCode} - ${response.reasonPhrase}',
        );
      }
    } catch (e) {
      log('Exception in getapps: $e');
    }
  }

  List<SearchResult> detailsListByName = [];
  Future<List<SearchResult>?> getMovieDetailsByName(String name) async {
    String cleanedName = name.replaceAll(RegExp(r'\(\d{4}\)'), '').trim();
    String newName = cleanedName.replaceAll(' ', '+');
    String url = '$baseUrl/search/movie?query=$newName&$apiKey';
    isLoading = true;
    notifyListeners();
    detailsListByName = [];
    try {
      final response = await _dio.get(url);

      if (response.statusCode == 200) {
        var shows = response.data['results'] as List;
        detailsListByName = shows.map((m) => SearchResult.fromJson(m)).toList();
        log('Success: $detailsListByName');
        isLoading = false;
        notifyListeners();
        return detailsListByName;
      } else {
        log('Error: ${response.statusCode} error');
        isLoading = false;
        detailsListByName = [];
        notifyListeners();
        return detailsListByName;
      }
    } catch (error) {
      log('Catch Error: $error');
      detailsListByName = [];
      isLoading = false;
      notifyListeners();
      return detailsListByName;
    }
  }

  Future<List<SearchResult>?> getMovieDetailsByName1(String name) async {
    String cleanedName = name.replaceAll(RegExp(r'\(\d{4}\)'), '').trim();
    String newName = cleanedName.replaceAll(' ', '+');
    String url = '$baseUrl/search/movie?query=$newName&$apiKey';

    List<SearchResult> slist = [];
    try {
      final response = await _dio.get(url);

      if (response.statusCode == 200) {
        var shows = response.data['results'] as List;
        slist = shows.map((m) => SearchResult.fromJson(m)).toList();
        log('Success: $detailsListByName');

        return slist;
      } else {
        log('Error: ${response.statusCode} error');

        slist = [];

        return slist;
      }
    } catch (error) {
      log('Catch Error: $error');
      slist = [];
      return slist;
    }
  }

  Future<MovieDetail?> getMovieDetail(String movieId) async {
    try {
      final url = '$baseUrl/movie/$movieId?$apiKey';
      final response = await _dio.get(url);
      MovieDetail movie = MovieDetail.fromJson(response.data);
      log('Single Movie Details: ${movie.title}');
      return movie;
    } catch (error, stacktrace) {
      log('getMovieDetail error: $error\n$stacktrace');
      return null;
    }
  }

  Future<List<Results>> getRecommendedMovie(String movieId) async {
    try {
      List<Results> movieList = [];
      final url = '$baseUrl/movie/$movieId/recommendations?$apiKey&page=1';
      final response = await _dio.get(url);
      var movies = response.data['results'] as List? ?? [];
      movieList = movies.map((m) => Results.fromJson(m)).toList();
      return movieList;
    } catch (error, stacktrace) {
      log('getRecommendedMovie error: $error\n$stacktrace');
      return [];
    }
  }

  Future<String> getTrailerLink(String movieId, String mediaType) async {
    try {
      final url = '$baseUrl/$mediaType/$movieId/videos?$apiKey';
      final response = await _dio.get(url);
      var videos = response.data['results'] as List? ?? [];
      List<VideoResults> videosList = videos
          .map((m) => VideoResults.fromJson(m))
          .toList();
      var trailerLink = 'dQw4w9WgXcQ'; // Rick Roll
      for (var i = 0; i < videosList.length; i++) {
        if (videosList[i].site == 'YouTube' &&
            videosList[i].type == 'Trailer') {
          trailerLink = videosList[i].key.toString();
        }
      }
      return 'https://www.youtube.com/watch?v=$trailerLink';
    } catch (error, stacktrace) {
      log('getTrailerLink error: $error\n$stacktrace');
      return 'https://www.youtube.com/watch?v=dQw4w9WgXcQ';
    }
  }

  Future<List<Genres>> getMovieGenres(String movieId, String mediaType) async {
    try {
      List<Genres> genresList = [];
      final url = '$baseUrl/$mediaType/$movieId?$apiKey';
      final response = await _dio.get(url);
      var genres = response.data['genres'] as List? ?? [];
      genresList = genres.map((m) => Genres.fromJson(m)).toList();
      return genresList;
    } catch (error, stacktrace) {
      log('getMovieGenres error: $error\n$stacktrace');
      return [];
    }
  }
}

void _showSnackbar(String message) {
  Get.snackbar(
    'Error',
    message,
    snackPosition: SnackPosition.TOP,
    backgroundColor: Colors.redAccent,
    colorText: Colors.white,
    duration: const Duration(seconds: 3),
  );
}
