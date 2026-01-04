import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeBrown = Colors.brown[800]!;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text('À propos', style: GoogleFonts.playfairDisplay(color: themeBrown, fontSize: 22, fontWeight: FontWeight.bold)),
      ),
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Notre Boutique', style: GoogleFonts.playfairDisplay(fontSize: 20, fontWeight: FontWeight.w700, color: themeBrown)),
                    const SizedBox(height: 8),
                    Text(
                      'Version 1.0.0',
                      style: GoogleFonts.inter(color: Colors.grey[700]),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Notre boutique e‑commerce propose une sélection soignée de produits de qualité, réunissant mode, maison et accessoires. Nous privilégions l\'expérience utilisateur, la simplicité d\'achat et un service client réactif.',
                      style: GoogleFonts.inter(fontSize: 14, color: Colors.grey[800]),
                    ),
                    const SizedBox(height: 12),
                    Text('Fonctionnalités principales', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    BulletText('Catalogue produit riche et recherche intelligente'),
                    BulletText('Panier et checkout sécurisé'),
                    BulletText('Gestion des favoris et avis clients'),
                    BulletText('Support client intégré'),
                    const SizedBox(height: 12),
                    Text('Contact', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    Text('support@notreboutique.example', style: GoogleFonts.inter(color: Colors.grey[700])),
                    const SizedBox(height: 12),
                    Text('Confidentialité & Conditions', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    Text('Toutes les données utilisateurs sont traitées conformément à notre politique de confidentialité. Pour plus de détails, consultez le site web ou contactez le support.', style: GoogleFonts.inter(color: Colors.grey[700])),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class BulletText extends StatelessWidget {
  final String text;
  const BulletText(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('•  ', style: TextStyle(fontSize: 18)),
          Expanded(child: Text(text, style: GoogleFonts.inter(color: Colors.grey[800]))),
        ],
      ),
    );
  }
}
