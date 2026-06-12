# REST API Flutter Demo

A small Flutter app that replicates the core lesson from the video: making GET
and POST requests with the `http` package against the JSONPlaceholder API.

## What it does

- Fetches posts from `https://jsonplaceholder.typicode.com/posts`
- Displays loading, empty, error, and loaded states
- Sends a new post with a POST request
- Shows the created post response returned by the API

## Run

If platform folders are missing, generate them first:

```sh
flutter create .
```

Then fetch dependencies and run:

```sh
flutter pub get
flutter run
```

## Test

```sh
flutter test
```
