.PHONY: linux android ios ios_release macos windows web run clean analyze pubget

linux:
	flutter run -d linux

android:
	flutter run -d android

ios:
	flutter run -d ios

ios_release:
	flutter build ipa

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

release:
	@read -p "Type d'incrémentation (build [b]/patch [p]/minor [m]/major [M]) : " TYPE; \
	VERSION=$$(grep '^version:' pubspec.yaml | awk '{print $$2}'); \
	BASE=$${VERSION%+*}; \
	BUILD=$${VERSION#*+}; \
	MAJOR=$$(echo $$BASE | cut -d. -f1); \
	MINOR=$$(echo $$BASE | cut -d. -f2); \
	PATCH=$$(echo $$BASE | cut -d. -f3); \
	case "$$TYPE" in \
		b) BUILD=$$((BUILD + 1)) ;; \
		p) PATCH=$$((PATCH + 1)); BUILD=$$((BUILD + 1)) ;; \
		m) MINOR=$$((MINOR + 1)); PATCH=0; BUILD=$$((BUILD + 1)) ;; \
		M) MAJOR=$$((MAJOR + 1)); MINOR=0; PATCH=0; BUILD=$$((BUILD + 1)) ;; \
		*) echo "Type invalide"; exit 1 ;; \
	esac; \
	NEW_VERSION="$$MAJOR.$$MINOR.$$PATCH+$$BUILD"; \
	perl -0777 -i -pe 's/^version:\s*.*/version: '"$$NEW_VERSION"'/m' pubspec.yaml; \
	echo "Nouvelle version: $$NEW_VERSION"; \
	flutter build apk --release