import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:smart_scan_invoice/src/features/home/presentation/screens/invoice_detail_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class InvoicesListScreen extends StatelessWidget {
  const InvoicesListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes Factures'),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    final supabase = Supabase.instance.client;
    final query = supabase
        .from('invoices')
        .select()
        .order('created_at', ascending: false);

    return FutureBuilder<List<Map<String, dynamic>>>(
      future: query,
      builder: (context, snapshot) => _buildList(context, snapshot),
    );
  }

  Widget _buildList(
      BuildContext context, AsyncSnapshot<List<Map<String, dynamic>>> snapshot) {
          if (snapshot.hasError) {
            String errorMessage = 'Erreur: ${snapshot.error}';
            if (snapshot.error.toString().contains('permission-denied')) {
              errorMessage = 'Accès refusé. Vérifiez les politiques RLS dans le tableau de bord Supabase.';
            }
            return Center(child: Padding(padding: const EdgeInsets.all(16), child: Text(errorMessage, textAlign: TextAlign.center, style: const TextStyle(color: Colors.red))));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Aucune facture trouvée'));
          }

          return ListView.builder(
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) {
              final data = snapshot.data![index];
              final String name = data['folder_name'] ?? 'Sans nom';
              final String status = data['status'] ?? 'Inconnu';
              final int pageCount = data['page_count'] ?? 0;
              final List<dynamic> urls = data['image_urls'] ?? [];
              final String? firstImage = urls.isNotEmpty ? urls.first as String : null;

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                child: ListTile(
                  leading: firstImage != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: Image.network(
                            firstImage,
                            width: 50,
                            height: 50,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                const Icon(Icons.broken_image),
                          ),
                        )
                      : const Icon(Icons.description),
                  title: Text(name),
                  subtitle: Text('$pageCount pages - Statut: $status'),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => InvoiceDetailScreen(
                          folderName: name,
                          imageUrls: List<String>.from(urls),
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          );
  }
}