import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AddressesScreen extends StatelessWidget {
  const AddressesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeBrown = Colors.brown[800]!;

    final addresses = [
      {
        'title': 'Boutique Centrale',
        'line1': '12 Rue de la République',
        'line2': '75001 Paris, France',
        'phone': '+33 1 23 45 67 89'
      },
      {
        'title': 'Showroom Lyon',
        'line1': '45 Avenue des Frères Lumière',
        'line2': '69008 Lyon, France',
        'phone': '+33 4 98 76 54 32'
      },
      {
        'title': 'Pop-up Marseille',
        'line1': '8 Quai du Port',
        'line2': '13002 Marseille, France',
        'phone': '+33 4 12 34 56 78'
      },
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text('Adresses', style: GoogleFonts.playfairDisplay(color: themeBrown, fontSize: 22, fontWeight: FontWeight.bold)),
      ),
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView.builder(
          itemCount: addresses.length,
          itemBuilder: (context, index) {
            final a = addresses[index];
            return Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 2,
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(14.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.storefront, color: themeBrown),
                        const SizedBox(width: 8),
                        Text(a['title']!, style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(a['line1']!, style: GoogleFonts.inter(color: Colors.grey[800])),
                    Text(a['line2']!, style: GoogleFonts.inter(color: Colors.grey[800])),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.phone, size: 16, color: Colors.grey),
                        const SizedBox(width: 6),
                        Text(a['phone']!, style: GoogleFonts.inter(color: Colors.grey[700])),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
