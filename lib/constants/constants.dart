import 'dart:io';

import 'package:movie_finder/models/apps_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

double myheight = 0;

double mywidth = 0;
bool isopenadready = false;
bool consentstatus = false;

late SharedPreferences prefs;

String selectedVidepPath = '';

// Estimated time on loading
Duration estimatedDuration = const Duration(seconds: 30);

int pickIndex = -1;

// Internet
bool isInternetAvailable = false;

// API Message
String serverMessage = '';

// Processing file message
String filemessage = '';
bool showopenad = false;

// Apps Ads
String adurllink = Platform.isAndroid
    ? 'https://appexsoft.appsgrid.co/json/MovieFinder-androidads.json'
    : 'https://appexsoft.appsgrid.co/json/MovieFinder-androidads.json';
List<AppsModel> apps = [];

// 2nd API variables
const String baseUrl = 'https://api.themoviedb.org/3';
const String apiKey = 'api_key=87267875e4cc1c97f29cdf92c2d3569e';
