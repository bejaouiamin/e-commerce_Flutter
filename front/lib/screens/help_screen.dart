import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeBrown = Colors.brown[800]!;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text('Aide', style: GoogleFonts.playfairDisplay(color: themeBrown, fontSize: 22, fontWeight: FontWeight.bold)),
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
                    Text('FAQ & Support', style: GoogleFonts.playfairDisplay(fontSize: 20, fontWeight: FontWeight.w700, color: themeBrown)),
                    const SizedBox(height: 8),
                    Text('Comment passer une commande?', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    Text('1. Parcourez le catalogue et ajoutez des produits au panier.\n2. Allez dans le panier et procédez au paiement via notre checkout sécurisé.', style: GoogleFonts.inter(color: Colors.grey[800])),
                    const SizedBox(height: 10),
                    Text('Modes de paiement', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    Text('Nous acceptons les cartes bancaires (Visa, MasterCard) et les paiements via Stripe.', style: GoogleFonts.inter(color: Colors.grey[800])),
                    const SizedBox(height: 10),
                    Text('Livraison & Retours', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    Text('Les options de livraison et les délais sont indiqués lors du checkout. Pour les retours, contactez le support dans les 14 jours suivant la réception.', style: GoogleFonts.inter(color: Colors.grey[800])),
                    const SizedBox(height: 10),
                    Text('Contact Support', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    Text('Pour toute aide supplémentaire, écrivez à support@notreboutique.example ou utilisez le formulaire de contact sur le site.', style: GoogleFonts.inter(color: Colors.grey[800])),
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
