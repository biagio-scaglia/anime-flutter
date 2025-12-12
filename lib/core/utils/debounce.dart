import 'dart:async';
import 'package:flutter/material.dart';

// Utility per il debounce
// Aspetta che l'utente smetta di digitare prima di eseguire una funzione
// Utile per la ricerca: evita di fare troppe chiamate API mentre l'utente digita
class Debouncer {
  // Timer che conta i millisecondi
  Timer? _timer;

  // Durata del debounce (quanto aspettare)
  final Duration duration;

  // Funzione da eseguire dopo il debounce
  final VoidCallback callback;

  Debouncer({
    required this.duration,
    required this.callback,
  });

  // Chiama questo metodo ogni volta che l'utente digita
  // Se l'utente digita di nuovo prima che scada il timer, resetta tutto
  void call() {
    // Cancella il timer precedente se esiste
    _timer?.cancel();
    
    // Crea un nuovo timer che eseguirà la callback dopo la durata
    _timer = Timer(duration, callback);
  }

  // Cancella il debounce (utile quando cambi pagina)
  void cancel() {
    _timer?.cancel();
    _timer = null;
  }

  // Distrugge il debouncer (chiama quando non serve più)
  void dispose() {
    cancel();
  }
}

