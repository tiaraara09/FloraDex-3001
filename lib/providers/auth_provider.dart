import 'dart:async';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart'
    show FirebaseAuth, FirebaseAuthException, User;

// Mengelola proses login, pendaftaran, dan logout menggunakan Firebase Auth.
class AuthProvider extends ChangeNotifier {
  AuthProvider() {
    // Memberi tahu pendengar setiap kali status autentikasi berubah.
    _subscription = _auth.authStateChanges().listen((_) {
      notifyListeners();
    });
  }

  final FirebaseAuth _auth = FirebaseAuth.instance;
  StreamSubscription<User?>? _subscription;

  bool _isLoading = false;
  String? _errorMessage;

  User? get currentUser => _auth.currentUser;

  // Nama lain dari currentUser, digunakan oleh bagian aplikasi lainnya.
  User? get user => _auth.currentUser;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Masuk dengan email dan password. Mengembalikan true bila berhasil.
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return true;
    } on FirebaseAuthException catch (e) {
      // Mencatat kode kesalahan asli untuk keperluan penelusuran.
      debugPrint('Auth error (login): ${e.code} - ${e.message}');
      _errorMessage = _getErrorMessage(e.code);
      return false;
    } catch (e) {
      debugPrint('Error tidak terduga (login): $e');
      _errorMessage = 'Terjadi kesalahan. Coba lagi.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Mendaftarkan akun baru. Mengembalikan true bila berhasil.
  Future<bool> register({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return true;
    } on FirebaseAuthException catch (e) {
      // Mencatat kode kesalahan asli untuk keperluan penelusuran.
      debugPrint('Auth error (register): ${e.code} - ${e.message}');
      _errorMessage = _getErrorMessage(e.code);
      return false;
    } catch (e) {
      debugPrint('Error tidak terduga (register): $e');
      _errorMessage = 'Terjadi kesalahan. Coba lagi.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Keluar dari akun.
  Future<void> logout() async {
    await _auth.signOut();
  }

  // Menghapus pesan kesalahan yang sedang ditampilkan.
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Menerjemahkan kode kesalahan Firebase menjadi pesan bahasa Indonesia.
  String _getErrorMessage(String code) {
    switch (code) {
      case 'invalid-email':
        return 'Format email tidak valid.';
      case 'user-not-found':
      case 'invalid-credential':
      case 'wrong-password':
        return 'Email atau password tidak sesuai.';
      case 'email-already-in-use':
        return 'Email sudah terdaftar.';
      case 'weak-password':
        return 'Password terlalu lemah.';
      case 'network-request-failed':
        return 'Periksa koneksi internet.';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Coba lagi nanti.';
      case 'operation-not-allowed':
      case 'configuration-not-found':
        return 'Metode Email/Password belum diaktifkan di Firebase.';
      default:
        // Menyertakan kode agar penyebabnya dapat diketahui.
        return 'Terjadi kesalahan ($code).';
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}