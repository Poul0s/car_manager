.PHONY: linux android ios macos windows web run clean analyze pubget

linux:
	flutter run -d linux

android:
	flutter run -d android

ios:
	flutter run -d ios

macos:
	flutter run -d macos

windows:
	flutter run -d windows

web:
	flutter run -d web

run:
	flutter run

clean:
	flutter clean

analyze:
	flutter analyze

pubget:
	flutter pub get

build_runner_build:
	dart run build_runner build

build_runner_watch:
	dart run build_runner watch