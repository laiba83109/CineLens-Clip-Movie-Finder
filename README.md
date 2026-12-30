# CineLens Clip Movie Finder

CineLens helps a user find a movie or TV show from a **screenshot**, a **short video clip**, a **video link**, or by **typing the title**. After a match, it shows the poster, rating, story, cast, and trailer.

This repository contains two products:

- **Android app** — Flutter / Dart
- **Website** — HTML, CSS, and JavaScript

They do the same job, but they are **not the same codebase**.

**Student:** Laiba Ajmal  
**Roll No:** 034  
**Course:** HCI and Computer Graphics  
**University:** Fatima Jinnah Women University

---

## Live links

- GitHub: [https://github.com/laiba83109/CineLens-Clip-Movie-Finder](https://github.com/laiba83109/CineLens-Clip-Movie-Finder)
- Website: [https://cinelens-clip-movie-finder.web.app](https://cinelens-clip-movie-finder.web.app)
- Also: [https://cinelens-clip-movie-finder.firebaseapp.com](https://cinelens-clip-movie-finder.firebaseapp.com)
- Privacy Policy: [https://cinelens-clip-movie-finder.web.app/privacy](https://cinelens-clip-movie-finder.web.app/privacy)
- Android app: [Google Play](https://play.google.com/store/apps/details?id=com.appexsoft.cinelens.moviefinder)

---

## Screenshots

### Website

![CineLens website home](docs/screenshots/website-home.png)

![CineLens website movie details](docs/screenshots/website-details.png)

### Android app

<p>
  <img src="docs/screenshots/app-home.png" alt="CineLens app home" width="240" />
  <img src="docs/screenshots/app-details.png" alt="CineLens app movie details" width="240" />
</p>

---

## Features

- Find a movie from an image or screenshot
- Find a movie from a short video clip
- Find a movie from a YouTube or video URL
- Search by movie or TV show name
- Browse trending and top-rated titles
- Open full details with cast, rating, and trailer

Website screens include Home, Find by image, Find by video clip, Find by URL, Match results, Search results, Trending, Top rated, Movie details, TV details, About, Contact, and Privacy Policy.

---

## Technology

| Part | Stack |
| --- | --- |
| Android app | Flutter, Dart |
| Website | HTML, CSS, JavaScript |
| Movie information | TMDB API |
| Scene recognition | CineLens recognition service |
| App services | Firebase Analytics, Crashlytics, Messaging |
| Website hosting | Firebase Hosting |

**How a search works**

1. The user gives an image, clip, URL, or title.
2. If a scene is given, the recognition service returns a movie name.
3. The app or website searches that name on TMDB.
4. The details screen opens.

TMDB gives movie information. It does **not** match the screenshot. Scene matching is done by the recognition service.

---

## Project folders

```text
movie_finder_new/
  lib/                 Flutter Android app
  public/              Website files for Firebase Hosting
  docs/screenshots/    Images used in this README
  firebase.json        Firebase Hosting settings
  README.md            This file
```

---

## Run the Android app

You need Flutter installed.

```bash
flutter pub get
flutter run
```

Package name: `com.appexsoft.cinelens.moviefinder`

---

## Run the website locally

The website files are in the `public` folder.

```bash
cd public
python3 -m http.server 8080
```

Then open [http://localhost:8080](http://localhost:8080).

---

## Deploy the website

Firebase Hosting publishes the `public` folder.

```bash
firebase deploy --only hosting
```

Firebase Hosting only stores the website files. Movie matching still happens on the recognition server, and movie details still come from TMDB.

---

## App and website difference

- The app installs on Android. The website opens in a browser.
- The app includes ads, in-app purchase, notifications, and a home-screen widget.
- The website needs no install and has About, Contact, and Privacy pages.
- On the app, a video file can be sent for matching.
- On the website, the browser takes a few frames from the clip and sends those pictures for matching.

---

## Note

This product uses the TMDB API but is not endorsed or certified by TMDB.
