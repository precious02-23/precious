import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../data/services/marketplace_service.dart';

class MarketplacePage extends StatelessWidget {
  const MarketplacePage({super.key});

  @override
  Widget build(BuildContext context) {
    final service = MarketplaceService();
    return Scaffold(
      appBar: AppBar(title: const Text('Tour Guide Marketplace')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: service.streamListings(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final docs = snap.data?.docs ?? [];
          if (docs.isEmpty) {
            return const Center(child: Text('No listings yet'));
          }
          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, i) {
              final d = docs[i].data();
              return ListTile(
                title: Text(d['name'] ?? 'Guide'),
                subtitle: Text(d['languages']?.join(', ') ?? ''),
                trailing: Text(d['price']?.toString() ?? ''),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () async {
          final uid = FirebaseAuth.instance.currentUser?.uid;
          if (uid == null) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Sign in to create a listing')),
            );
            return;
          }
          await service.createListing({
            'name': 'Sample Guide',
            'languages': ['en'],
            'price': 20,
            'userId': uid,
          });
        },
      ),
    );
  }
}
