import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'dummy_data.dart';

/// MigrationService — seeds Firestore with all app_data on first launch.
///
/// Collections written:
///   /products/{id}          — all 12 products from DummyData
///   /app_data/meta          — categories, trendingProductIds, recentSearches
///
/// It is SAFE to call [runIfNeeded] on every cold start — it checks whether
/// the products collection is already populated before doing any writes.
class MigrationService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ── Public API ────────────────────────────────────────────────────────────

  /// Runs migration only when Firestore has no products yet (first launch).
  static Future<void> runIfNeeded() async {
    try {
      final snap = await _db.collection('products').limit(1).get();
      if (snap.docs.isEmpty) {
        debugPrint('[Migration] No products found — seeding Firestore…');
        await _seedProducts();
        await _seedAppMeta();
        debugPrint('[Migration] ✅ Done — Firestore seeded successfully.');
      } else {
        debugPrint('[Migration] ✅ Products already exist — skipping seed.');
      }
    } catch (e) {
      // Migration errors must NEVER crash the app — just log and continue.
      debugPrint('[Migration] ⚠️ Error during migration: $e');
    }
  }

  /// Force re-seeds all data regardless of existing content.
  /// Use this in dev/admin flows when you need a clean reset.
  static Future<void> forceReseed() async {
    try {
      debugPrint('[Migration] Force re-seeding Firestore…');
      await _seedProducts();
      await _seedAppMeta();
      debugPrint('[Migration] ✅ Force re-seed complete.');
    } catch (e) {
      debugPrint('[Migration] ⚠️ Error during force re-seed: $e');
    }
  }

  // ── Private Helpers ───────────────────────────────────────────────────────

  /// Writes all products from DummyData to /products/{id} using a batch.
  static Future<void> _seedProducts() async {
    final batch = _db.batch();

    for (final product in DummyData.products) {
      final ref = _db.collection('products').doc(product['id'] as String);
      // Add server-side timestamp for auditing
      batch.set(ref, {
        ...product,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }

    await batch.commit();
    debugPrint(
        '[Migration]   → Seeded ${DummyData.products.length} products');
  }

  /// Writes app-level metadata to /app_data/meta.
  static Future<void> _seedAppMeta() async {
    await _db.collection('app_data').doc('meta').set({
      'categories': DummyData.categories,
      'trendingProductIds': DummyData.trendingProductIds,
      'recentSearches': DummyData.recentSearches,
      'seededAt': FieldValue.serverTimestamp(),
      'schemaVersion': 1,
    });
    debugPrint('[Migration]   → Seeded app_data/meta');
  }
}
