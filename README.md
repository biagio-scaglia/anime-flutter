# 🚀 NeoOtaku Chill App

App Flutter super semplice e leggibile per esplorare anime e manga usando Jikan API (MyAnimeList).

**Versione "anche un bambino stupido capisce il codice"** 😎

## ✨ Features

- 🏠 **Home** - Top anime più popolari
- 🔍 **Search** - Cerca anime e manga con debounce intelligente
- ❤️ **Wishlist** - Salva i tuoi anime preferiti localmente
- 👤 **Profilo** - Personalizza il tuo profilo otaku
- 🌙 **Tema Dark/Light** - Scegli il tuo vibe

## 🛠️ Setup

```bash
# Installa le dipendenze
flutter pub get

# Avvia l'app
flutter run
```

## 📡 API

Usa [Jikan API](https://api.jikan.moe/v4/) (completamente gratuita):
- Top anime: `/top/anime`
- Search anime: `/anime?q=QUERY`
- Search manga: `/manga?q=QUERY`
- Dettaglio: `/anime/ID`

## 🏗️ Architettura

- **Riverpod 2** - State management
- **GoRouter** - Navigation
- **Dio** - HTTP client con retry per rate limit
- **SharedPreferences** - Storage locale per wishlist e profilo
- **Cache in-memory** - Ottimizzazione chiamate API

## 📁 Struttura Progetto

```
lib/
  app/          # Router e tema
  features/     # Pagine dell'app
  data/         # Modelli, API client, repository
  core/         # Widget riutilizzabili e utilities
```

## 🎨 Design

Palette neo minimal:
- Sfondo scuro: `#0F0F0F`
- Card: `#1A1A1A`
- Accento blu: `#3B82F6`
- Accento rosa: `#EC4899`

## 📝 Note

Codice super commentato e leggibile, perfetto per imparare Flutter! 🎌

