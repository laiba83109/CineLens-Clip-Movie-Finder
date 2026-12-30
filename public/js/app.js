const TMDB = "https://api.themoviedb.org/3";
const API_KEY = "87267875e4cc1c97f29cdf92c2d3569e";
const IMG = "https://image.tmdb.org/t/p";
const PLAY_STORE =
  "https://play.google.com/store/apps/details?id=com.appexsoft.cinelens.moviefinder&hl=en";
const FINDER_HOST = "http://moviefinder.iqrasity.org";
const FINDER_PROXIES = [
  (url) => `https://corsnova.artanvrajolli.workers.dev/?url=${encodeURIComponent(url)}`,
  (url) => `https://freeproxy.dev/p?url=${encodeURIComponent(url)}`,
];
const FINDER_TIMEOUT_MS = 50000;
const RESULTS_KEY = "cinelens_finder_results";

const SCREENS = [
  { path: "#/", name: "Home" },
  { path: "#/find-image", name: "Find by image" },
  { path: "#/find-video", name: "Find by video clip" },
  { path: "#/find-url", name: "Find by URL" },
  { path: "#/results", name: "Match results" },
  { path: "#/search?q=Inception", name: "Search results" },
  { path: "#/trending", name: "Trending movies & shows" },
  { path: "#/top-rated", name: "Top rated" },
  { path: "#/movie/155", name: "Movie details" },
  { path: "#/tv/1399", name: "TV show details" },
  { path: "#/about", name: "About" },
  { path: "#/contact", name: "Contact" },
  { path: "/privacy", name: "Privacy Policy" },
];

const app = document.getElementById("app");
const toastEl = document.getElementById("toast");
const overlay = document.getElementById("loading-overlay");
const loadingTitle = document.getElementById("loading-title");
const loadingCopy = document.getElementById("loading-copy");

const state = {
  related: new Set(),
};

function posterUrl(path, size = "w500") {
  return path ? `${IMG}/${size}${path}` : "";
}

function yearOf(item) {
  return (item.release_date || item.first_air_date || "").slice(0, 4);
}

function titleOf(item) {
  return item.title || item.name || "Untitled";
}

function mediaTypeOf(item) {
  if (item.media_type === "tv" || item.media_type === "movie") return item.media_type;
  return item.first_air_date || item.name ? "tv" : "movie";
}

function showToast(message) {
  toastEl.hidden = false;
  toastEl.textContent = message;
  clearTimeout(showToast.timer);
  showToast.timer = setTimeout(() => {
    toastEl.hidden = true;
  }, 3200);
}

function setLoading(visible, title = "Finding movie", copy = "This can take up to 30 seconds.") {
  overlay.hidden = !visible;
  loadingTitle.textContent = title;
  loadingCopy.textContent = copy;
}

async function tmdb(path, params = {}) {
  const url = new URL(`${TMDB}${path}`);
  url.searchParams.set("api_key", API_KEY);
  Object.entries(params).forEach(([key, value]) => url.searchParams.set(key, value));
  const response = await fetch(url);
  if (!response.ok) throw new Error("Movie database is unavailable right now.");
  return response.json();
}

async function finderRequest(path, body) {
  let lastError = new Error("Movie recognition is unavailable right now.");
  for (const makeUrl of FINDER_PROXIES) {
    const controller = new AbortController();
    const timer = setTimeout(() => controller.abort(), FINDER_TIMEOUT_MS);
    try {
      const response = await fetch(makeUrl(`${FINDER_HOST}${path}`), {
        method: "POST",
        body,
        signal: controller.signal,
      });
      const data = await response.json().catch(() => null);
      if (!response.ok || !data) {
        lastError = new Error((data && (data.error || data.detail)) || "Recognition failed.");
        continue;
      }
      if (data.error) throw new Error(data.error);
      return data;
    } catch (error) {
      lastError =
        error?.name === "AbortError"
          ? new Error("Movie recognition timed out. Please try again.")
          : error;
    } finally {
      clearTimeout(timer);
    }
  }
  throw lastError;
}

function parseRoute() {
  const hash = location.hash.replace(/^#/, "") || "/";
  const [path, queryString] = hash.split("?");
  const parts = path.split("/").filter(Boolean);
  return { parts, params: new URLSearchParams(queryString || "") };
}

function navigate(hash) {
  location.hash = hash;
}

function posterCard(item) {
  const type = mediaTypeOf(item);
  const image = posterUrl(item.poster_path);
  return `
    <a class="poster-card" href="#/${type}/${item.id}">
      ${image ? `<img src="${image}" alt="${titleOf(item)}" loading="lazy" />` : `<div class="empty-state">No poster</div>`}
      <div class="meta">
        <span class="badge">${item.vote_average ? Number(item.vote_average).toFixed(1) : "NR"}</span>
        <h3>${titleOf(item)}</h3>
        <p>${yearOf(item) || type.toUpperCase()}</p>
      </div>
    </a>
  `;
}

function saveFinderResults(payload) {
  sessionStorage.setItem(RESULTS_KEY, JSON.stringify(payload));
}

function loadFinderResults() {
  try {
    return JSON.parse(sessionStorage.getItem(RESULTS_KEY) || "null");
  } catch {
    return null;
  }
}

async function renderHome() {
  app.innerHTML = `<div class="empty-state">Loading CineLens…</div>`;
  const [trending, topRated, shows] = await Promise.all([
    tmdb("/trending/movie/day"),
    tmdb("/movie/top_rated"),
    tmdb("/trending/tv/day"),
  ]);
  const hero = trending.results.find((item) => item.backdrop_path) || trending.results[0];
  app.innerHTML = `
    <section class="hero">
      <div class="hero-bg" style="background-image:url('${posterUrl(hero.backdrop_path, "original")}')"></div>
      <div class="hero-content">
        <p class="eyebrow">CineLens Clip Movie Finder</p>
        <h1>Find the movie from any clip</h1>
        <p>Upload a screenshot, drop a short video, paste a link, or search by name. CineLens matches the scene and opens full movie details.</p>
        <div class="hero-actions">
          <a class="btn btn-primary" href="#/find-image">Find from a clip</a>
          <a class="btn btn-secondary" href="#/trending">Browse trending</a>
        </div>
      </div>
    </section>

    <section class="finder-grid">
      <a class="finder-card" href="#/find-image">
        <img src="/assets/search-image.png" alt="" />
        <div>
          <h3>Find by image</h3>
          <p>Upload a screenshot or photo from a movie scene.</p>
        </div>
      </a>
      <a class="finder-card" href="#/find-video">
        <img src="/assets/search-video.png" alt="" />
        <div>
          <h3>Find by video clip</h3>
          <p>Choose a short clip and let CineLens identify it.</p>
        </div>
      </a>
      <a class="finder-card" href="#/find-url">
        <img src="/assets/search-url.png" alt="" />
        <div>
          <h3>Find by URL</h3>
          <p>Paste a video link and match the movie or show.</p>
        </div>
      </a>
      <a class="finder-card" href="#/trending">
        <img src="/assets/trending.png" alt="" />
        <div>
          <h3>Trending movies & shows</h3>
          <p>See what people are watching today.</p>
        </div>
      </a>
    </section>

    <section class="section">
      <div class="section-head">
        <div>
          <p class="eyebrow">Today</p>
          <h2>Trending movies</h2>
        </div>
        <a class="btn btn-ghost" href="#/trending">See all</a>
      </div>
      <div class="row-scroll">${trending.results.map(posterCard).join("")}</div>
    </section>

    <section class="section">
      <div class="section-head">
        <div>
          <p class="eyebrow">Top rated</p>
          <h2>Crowd favorites</h2>
        </div>
        <a class="btn btn-ghost" href="#/top-rated">See all</a>
      </div>
      <div class="row-scroll">${topRated.results.map(posterCard).join("")}</div>
    </section>

    <section class="section">
      <div class="section-head">
        <div>
          <p class="eyebrow">Television</p>
          <h2>Trending shows</h2>
        </div>
      </div>
      <div class="row-scroll">${shows.results.map((item) => posterCard({ ...item, media_type: "tv" })).join("")}</div>
    </section>
  `;
}

async function renderSearch(query) {
  if (!query) {
    app.innerHTML = `<div class="empty-state">Type a movie or show name to search.</div>`;
    return;
  }
  app.innerHTML = `<div class="empty-state">Searching for “${query}”…</div>`;
  const data = await tmdb("/search/multi", { query, include_adult: "false" });
  const results = (data.results || []).filter((item) => item.media_type !== "person");
  app.innerHTML = `
    <section class="section-head">
      <div>
        <p class="eyebrow">Search results</p>
        <h2>${results.length} results for “${query}”</h2>
      </div>
    </section>
    ${
      results.length
        ? `<div class="poster-grid">${results.map(posterCard).join("")}</div>`
        : `<div class="empty-state">No movies found for that search.</div>`
    }
  `;
}

async function renderCatalog(kind) {
  app.innerHTML = `<div class="empty-state">Loading titles…</div>`;
  if (kind === "trending") {
    const [movies, shows] = await Promise.all([
      tmdb("/trending/movie/day"),
      tmdb("/trending/tv/day"),
    ]);
    app.innerHTML = `
      <section class="section">
        <div class="section-head">
          <div>
            <p class="eyebrow">Trending</p>
            <h2>Trending movies</h2>
          </div>
        </div>
        <div class="poster-grid">${movies.results.map(posterCard).join("")}</div>
      </section>
      <section class="section">
        <div class="section-head"><h2>Trending shows</h2></div>
        <div class="poster-grid">${shows.results.map((item) => posterCard({ ...item, media_type: "tv" })).join("")}</div>
      </section>
    `;
    return;
  }

  const [movies, shows] = await Promise.all([tmdb("/movie/top_rated"), tmdb("/tv/top_rated")]);
  app.innerHTML = `
    <section class="section">
      <div class="section-head">
        <div>
          <p class="eyebrow">Top rated</p>
          <h2>Top rated movies</h2>
        </div>
      </div>
      <div class="poster-grid">${movies.results.map(posterCard).join("")}</div>
    </section>
    <section class="section">
      <div class="section-head"><h2>Top rated shows</h2></div>
      <div class="poster-grid">${shows.results.map((item) => posterCard({ ...item, media_type: "tv" })).join("")}</div>
    </section>
  `;
}

async function renderDetail(type, id) {
  app.innerHTML = `<div class="empty-state">Loading details…</div>`;
  const data = await tmdb(`/${type}/${id}`, {
    append_to_response: "credits,videos,recommendations",
  });
  const trailer = (data.videos?.results || []).find(
    (video) => video.site === "YouTube" && video.type === "Trailer"
  );
  const recs = data.recommendations?.results || [];
  const cast = (data.credits?.cast || []).slice(0, 6).map((person) => person.name);
  app.innerHTML = `
    <section class="detail-layout">
      <div class="detail-poster">
        ${
          data.poster_path
            ? `<img src="${posterUrl(data.poster_path)}" alt="${titleOf(data)}" />`
            : `<div class="panel empty-state">No poster</div>`
        }
      </div>
      <div class="detail-copy">
        <p class="eyebrow">${type === "tv" ? "TV show details" : "Movie details"}</p>
        <h1>${titleOf(data)}</h1>
        <div class="genre-row">
          <span class="badge">${data.vote_average ? Number(data.vote_average).toFixed(1) : "NR"} / 10</span>
          <span class="badge">${yearOf(data) || "Unknown year"}</span>
          ${data.runtime ? `<span class="badge">${data.runtime} min</span>` : ""}
          ${data.number_of_seasons ? `<span class="badge">${data.number_of_seasons} seasons</span>` : ""}
          ${(data.genres || []).map((genre) => `<span class="badge">${genre.name}</span>`).join("")}
        </div>
        <p>${data.overview || "No overview is available for this title."}</p>
        ${cast.length ? `<p><strong>Cast:</strong> ${cast.join(", ")}</p>` : ""}
        <div class="detail-actions">
          <a class="btn btn-primary" href="${PLAY_STORE}" target="_blank" rel="noopener">Open in the app</a>
          <a class="btn btn-secondary" href="#/trending">More titles</a>
        </div>
        ${
          trailer
            ? `<iframe class="trailer-frame" src="https://www.youtube.com/embed/${trailer.key}" title="Trailer" allowfullscreen></iframe>`
            : ""
        }
      </div>
    </section>
    ${
      recs.length
        ? `<section class="section">
            <div class="section-head"><h2>More like this</h2></div>
            <div class="row-scroll">${recs.map((item) => posterCard({ ...item, media_type: type })).join("")}</div>
          </section>`
        : ""
    }
  `;
}

function renderFindImage() {
  app.innerHTML = `
    <section class="section-head">
      <div>
        <p class="eyebrow">Screen · Find by image</p>
        <h2>Find movie by image</h2>
        <p>Upload a screenshot or photo from a movie scene, just like the CineLens app.</p>
      </div>
    </section>
    <section class="panel">
      <img class="screen-art" src="/assets/search-image.png" alt="" />
      <label class="dropzone" id="dropzone">
        <input id="file-input" type="file" accept="image/*" />
        <strong>Drop a screenshot or click to browse</strong>
        <p class="muted">JPG or PNG screenshots from a movie scene work best.</p>
      </label>
    </section>
  `;
  bindFileFinder("image");
}

function renderFindVideo() {
  app.innerHTML = `
    <section class="section-head">
      <div>
        <p class="eyebrow">Screen · Find by video clip</p>
        <h2>Find movie by video clip</h2>
        <p>Choose a short clip. CineLens samples frames and matches the movie.</p>
      </div>
    </section>
    <section class="panel">
      <img class="screen-art" src="/assets/search-video.png" alt="" />
      <label class="dropzone" id="dropzone">
        <input id="file-input" type="file" accept="video/*" />
        <strong>Drop a video clip or click to browse</strong>
        <p class="muted">Short MP4 or WebM clips work best.</p>
      </label>
    </section>
  `;
  bindFileFinder("video");
}

function renderFindUrl() {
  app.innerHTML = `
    <section class="section-head">
      <div>
        <p class="eyebrow">Screen · Find by URL</p>
        <h2>Find movie by URL</h2>
        <p>Paste a YouTube or video link and CineLens will identify the title.</p>
      </div>
    </section>
    <section class="panel">
      <img class="screen-art" src="/assets/search-url.png" alt="" />
      <form class="url-form" id="url-form">
        <input id="video-url" type="url" placeholder="Paste a video URL" required />
        <button class="btn btn-primary" type="submit">Find movie</button>
      </form>
    </section>
  `;
  document.getElementById("url-form").addEventListener("submit", async (event) => {
    event.preventDefault();
    const value = document.getElementById("video-url").value.trim();
    if (!value) {
      showToast("Enter a valid video URL.");
      return;
    }
    const form = new FormData();
    form.append("video_url", value);
    await runFinder(
      "/process_video_from_url",
      form,
      "Reading the video link",
      "url",
      "URL matching can take up to a minute."
    );
  });
}

function bindFileFinder(mode) {
  const input = document.getElementById("file-input");
  const dropzone = document.getElementById("dropzone");
  dropzone.addEventListener("dragover", (event) => event.preventDefault());
  dropzone.addEventListener("drop", (event) => {
    event.preventDefault();
    if (event.dataTransfer.files[0]) handleFindFile(event.dataTransfer.files[0], mode);
  });
  input.addEventListener("change", () => {
    if (input.files[0]) handleFindFile(input.files[0], mode);
  });
}

async function handleFindFile(file, mode) {
  if (mode === "image") {
    if (!file.type.startsWith("image/")) {
      showToast("Please choose an image file.");
      return;
    }
    const form = new FormData();
    form.append("file", file, file.name || "scene.jpg");
    await runFinder("/process_image", form, "Scanning the screenshot", "image");
    return;
  }

  if (!file.type.startsWith("video/")) {
    showToast("Please choose a video file.");
    return;
  }

  setLoading(true, "Sampling the clip", "CineLens is grabbing frames from your video.");
  try {
    const frames = await extractFrames(file);
    const predictions = [];
    for (const frame of frames) {
      const form = new FormData();
      form.append("file", frame, "frame.jpg");
      const data = await finderRequest("/process_image", form);
      predictions.push(...(data.predictions || []));
    }
    setLoading(false);
    await finishFinder(predictions, "video");
  } catch (error) {
    setLoading(false);
    showToast(error.message || "Could not read that video.");
  }
}

function extractFrames(file) {
  return new Promise((resolve, reject) => {
    const video = document.createElement("video");
    video.preload = "auto";
    video.muted = true;
    video.playsInline = true;
    video.src = URL.createObjectURL(file);
    video.onloadedmetadata = async () => {
      try {
        const duration = Number.isFinite(video.duration) ? video.duration : 1;
        const stamps = [0.2, 0.5, 0.8].map((part) => Math.max(0.1, duration * part));
        const frames = [];
        for (const time of stamps) {
          await seekVideo(video, Math.min(time, Math.max(duration - 0.1, 0)));
          const canvas = document.createElement("canvas");
          canvas.width = video.videoWidth || 640;
          canvas.height = video.videoHeight || 360;
          canvas.getContext("2d").drawImage(video, 0, 0, canvas.width, canvas.height);
          const blob = await new Promise((done) => canvas.toBlob(done, "image/jpeg", 0.86));
          if (blob) frames.push(blob);
        }
        URL.revokeObjectURL(video.src);
        if (!frames.length) throw new Error("No frames could be captured from that video.");
        resolve(frames);
      } catch (error) {
        reject(error);
      }
    };
    video.onerror = () => reject(new Error("This video format could not be opened in the browser."));
  });
}

function seekVideo(video, time) {
  return new Promise((resolve) => {
    const onSeeked = () => {
      video.removeEventListener("seeked", onSeeked);
      resolve();
    };
    video.addEventListener("seeked", onSeeked);
    video.currentTime = time;
  });
}

async function runFinder(path, body, title, source, copy = "This can take up to 30 seconds.") {
  setLoading(true, title, copy);
  try {
    const data = await finderRequest(path, body);
    setLoading(false);
    await finishFinder(data.predictions || [], source);
  } catch (error) {
    setLoading(false);
    showToast(error.message || "Movie recognition failed. Please try again.");
  }
}

async function finishFinder(predictions, source) {
  saveFinderResults({ predictions, source, createdAt: Date.now() });
  navigate("/results");
}

async function renderResults() {
  const stored = loadFinderResults();
  if (!stored || !stored.predictions?.length) {
    app.innerHTML = `
      <section class="section-head">
        <div>
          <p class="eyebrow">Screen · Match results</p>
          <h2>No match yet</h2>
          <p>Find a movie from an image, video clip, or URL first.</p>
        </div>
      </section>
      <div class="hero-actions">
        <a class="btn btn-primary" href="#/find-image">Find by image</a>
        <a class="btn btn-secondary" href="#/find-video">Find by video clip</a>
        <a class="btn btn-secondary" href="#/find-url">Find by URL</a>
      </div>
    `;
    return;
  }

  const unique = [...new Set(stored.predictions.filter(Boolean))];
  state.related = new Set(unique.slice(0, 3));
  app.innerHTML = `<div class="empty-state">Matching titles…</div>`;
  const matches = [];
  for (const prediction of unique.slice(0, 5)) {
    const query = prediction.replace(/\(\d{4}\)/g, "").trim();
    const data = await tmdb("/search/movie", { query });
    if (data.results?.[0]) matches.push(data.results[0]);
  }

  app.innerHTML = `
    <div class="section-head">
      <div>
        <p class="eyebrow">Screen · Match results</p>
        <h2>This might be the movie</h2>
        <p>${unique[0]}</p>
      </div>
    </div>
    ${
      matches.length
        ? `<div class="result-grid">${matches
            .map(
              (item) => `
              <a class="result-card" href="#/movie/${item.id}">
                ${item.poster_path ? `<img src="${posterUrl(item.poster_path)}" alt="${titleOf(item)}" />` : ""}
                <div class="meta">
                  <h3>${titleOf(item)}</h3>
                  <p>${yearOf(item)}</p>
                </div>
              </a>`
            )
            .join("")}</div>`
        : `<div class="empty-state">No catalog match was found for those predictions.</div>`
    }
    <section class="panel" style="margin-top:22px">
      <h3>Alternative movies</h3>
      <p class="muted">Tap the names that look right, then search those titles.</p>
      <div class="chips" id="prediction-chips">
        ${unique
          .map(
            (word) =>
              `<button class="chip ${state.related.has(word) ? "active" : ""}" data-word="${word}">${word}</button>`
          )
          .join("")}
      </div>
      <div class="hero-actions">
        <button class="btn btn-primary" id="search-related">Search selected titles</button>
      </div>
    </section>
  `;

  app.querySelectorAll("[data-word]").forEach((chip) => {
    chip.addEventListener("click", () => {
      const word = chip.dataset.word;
      if (state.related.has(word)) state.related.delete(word);
      else state.related.add(word);
      chip.classList.toggle("active");
    });
  });
  document.getElementById("search-related")?.addEventListener("click", () => {
    const query = [...state.related].join(" ");
    if (!query) {
      showToast("Select at least one title.");
      return;
    }
    navigate(`/search?q=${encodeURIComponent(query)}`);
  });
}

function renderAbout() {
  app.innerHTML = `
    <section class="section-head">
      <div>
        <p class="eyebrow">Screen · About</p>
        <h2>About CineLens</h2>
        <p>CineLens Clip Movie Finder identifies movies from screenshots, clips, links, and titles. This website brings the same tools from the Android app into the browser.</p>
      </div>
    </section>
    <section class="panel">
      <h3>All screens</h3>
      <div class="screen-list">
        ${SCREENS.map(
          (screen, index) => `
            <a class="screen-link" href="${screen.path}">
              <span>${index + 1}</span>
              <strong>${screen.name}</strong>
            </a>`
        ).join("")}
      </div>
    </section>
  `;
}

function renderContact() {
  app.innerHTML = `
    <section class="section-head">
      <div>
        <p class="eyebrow">Screen · Contact</p>
        <h2>Contact and feedback</h2>
        <p>Send a note to the CineLens team. We read every message.</p>
      </div>
    </section>
    <section class="panel">
      <form class="stack-form contact-form" id="contact-form">
        <input id="contact-name" type="text" placeholder="Your name" required />
        <input id="contact-email" type="email" placeholder="Your email" required />
        <textarea id="contact-message" rows="5" placeholder="How can we help?" required></textarea>
        <button class="btn btn-primary" type="submit">Send feedback</button>
      </form>
      <p class="muted" style="margin-top:16px">You can also email <a href="mailto:appexsoft@gmail.com">appexsoft@gmail.com</a>.</p>
    </section>
  `;
  document.getElementById("contact-form").addEventListener("submit", (event) => {
    event.preventDefault();
    const name = document.getElementById("contact-name").value.trim();
    const email = document.getElementById("contact-email").value.trim();
    const message = document.getElementById("contact-message").value.trim();
    const subject = encodeURIComponent("CineLens website feedback");
    const body = encodeURIComponent(`Name: ${name}\nEmail: ${email}\n\n${message}`);
    window.location.href = `mailto:appexsoft@gmail.com?subject=${subject}&body=${body}`;
    showToast("Opening your email app…");
  });
}

function renderNotFound() {
  app.innerHTML = `
    <section class="section-head">
      <div>
        <p class="eyebrow">Screen · Not found</p>
        <h2>This scene is missing</h2>
        <p>The page you opened is not on the CineLens site.</p>
      </div>
    </section>
    <a class="btn btn-primary" href="#/">Back to home</a>
  `;
}

async function render() {
  const { parts, params } = parseRoute();
  document.getElementById("header-nav")?.classList.remove("open");
  try {
    if (!parts.length) await renderHome();
    else if (parts[0] === "search") await renderSearch(params.get("q") || "");
    else if (parts[0] === "trending") await renderCatalog("trending");
    else if (parts[0] === "top-rated") await renderCatalog("top-rated");
    else if (parts[0] === "find-image" || (parts[0] === "find" && params.get("mode") === "image")) {
      renderFindImage();
    } else if (parts[0] === "find-video" || (parts[0] === "find" && params.get("mode") === "video")) {
      renderFindVideo();
    } else if (parts[0] === "find-url" || (parts[0] === "find" && params.get("mode") === "url")) {
      renderFindUrl();
    } else if (parts[0] === "find") {
      navigate("/find-image");
      return;
    } else if (parts[0] === "results") await renderResults();
    else if (parts[0] === "about") renderAbout();
    else if (parts[0] === "contact") renderContact();
    else if ((parts[0] === "movie" || parts[0] === "tv") && parts[1]) {
      await renderDetail(parts[0], parts[1]);
    } else {
      renderNotFound();
    }
  } catch (error) {
    app.innerHTML = `<div class="empty-state">${error.message || "Something went wrong."}</div>`;
  }
  window.scrollTo({ top: 0, behavior: "smooth" });
}

document.getElementById("header-search").addEventListener("submit", (event) => {
  event.preventDefault();
  const query = document.getElementById("header-query").value.trim();
  if (query) navigate(`/search?q=${encodeURIComponent(query)}`);
});

document.getElementById("menu-toggle").addEventListener("click", () => {
  document.getElementById("header-nav").classList.toggle("open");
});

window.addEventListener("hashchange", render);
render();
