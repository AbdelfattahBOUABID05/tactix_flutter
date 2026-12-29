import 'package:material_ui/material_ui.dart';

import 'package:flutter_application_1/core/l10n/app_language.dart';

/// Provides the active language to every route, including dialogs and pickers.
class AppLocaleScope extends InheritedWidget {
  const AppLocaleScope({
    super.key,
    required this.language,
    required super.child,
  });

  final AppLanguage language;

  static AppLocaleScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppLocaleScope>();
    assert(scope != null, 'AppLocaleScope was not found in the widget tree.');
    return scope!;
  }

  @override
  bool updateShouldNotify(covariant AppLocaleScope oldWidget) {
    return language != oldWidget.language;
  }
}

class AppStrings {
  const AppStrings(this.language);

  final AppLanguage language;

  factory AppStrings.of(BuildContext context) {
    return AppStrings(AppLocaleScope.of(context).language);
  }

  String translate(
    String source, [
    Map<String, String> arguments = const <String, String>{},
  ]) {
    var value = language == AppLanguage.french
        ? (_french[source] ?? source)
        : source;
    for (final argument in arguments.entries) {
      value = value.replaceAll('{${argument.key}}', argument.value);
    }
    return value;
  }

  /// English source strings are the stable keys. User-entered values not present
  /// here are intentionally left unchanged when the language is switched.
  static const Map<String, String> _french = <String, String>{
    // Navigation and shared actions.
    "Home": "Accueil",
    "Formation": "Formation",
    "Players": "Joueurs",
    "Training": "Entraînement",
    "Profile": "Profil",
    "Matches": "Matchs",
    "Cancel": "Annuler",
    "Delete": "Supprimer",
    "Save": "Enregistrer",
    "Edit": "Modifier",
    "Switch to English": "Passer à l’anglais",
    "Switch to French": "Passer au français",

    // Authentication.
    "Continue to the coaching board": "Continuer vers le tableau d’entraînement",
    "Email": "Adresse e-mail",
    "Password": "Mot de passe",
    "Login": "Connexion",
    "Create account": "Créer un compte",
    "Create Tactix account": "Créer un compte Tactix",
    "Name": "Nom",
    "Role": "Rôle",
    "admin": "administrateur",
    "coach": "entraîneur",
    "Team ID": "ID de l’équipe",
    "Register": "S’inscrire",
    "Back to login": "Retour à la connexion",
    "Please enter your email and password": "Saisissez votre adresse e-mail et votre mot de passe",
    "Please enter your name": "Saisissez votre nom",
    "Enter a valid email address": "Saisissez une adresse e-mail valide",
    "Password must be at least 6 characters": "Le mot de passe doit contenir au moins 6 caractères",
    "Password should be at least 6 characters": "Le mot de passe doit contenir au moins 6 caractères",
    "Logging in...": "Connexion en cours...",
    "Creating account...": "Création du compte...",
    "Logging out...": "Déconnexion en cours...",
    "Restoring your session...": "Restauration de votre session...",
    "Check your email to confirm your account": "Vérifiez votre e-mail pour confirmer votre compte",
    "Account created. You can now log in": "Compte créé. Vous pouvez maintenant vous connecter",
    "Invalid login credentials": "Identifiants de connexion invalides",
    "Email not confirmed": "Adresse e-mail non confirmée",
    "User already registered": "Cet utilisateur est déjà enregistré",
    "Authentication is not configured. Add SUPABASE_URL and SUPABASE_ANON_KEY.": "L’authentification n’est pas configurée. Ajoutez SUPABASE_URL et SUPABASE_ANON_KEY.",
    "Authentication could not be initialized. Please try again later.": "L’authentification n’a pas pu être initialisée. Réessayez plus tard.",
    "Authentication failed. Please try again.": "L’authentification a échoué. Réessayez.",

    // Home.
    "Team overview": "Vue d’ensemble de l’équipe",
    "Welcome back, {name}. Your tactical board is ready for the next session.": "Bon retour, {name}. Votre tableau tactique est prêt pour la prochaine séance.",
    "Bench": "Banc",
    "Sessions": "Séances",
    "Instructions": "Instructions",
    "Quick navigation": "Navigation rapide",
    "Recent training sessions": "Séances d’entraînement récentes",
    "{duration} min": "{duration} min",

    // Matches.
    "Add Match": "Ajouter un match",
    "Edit Match": "Modifier le match",
    "Update Match": "Mettre à jour le match",
    "Save Match": "Enregistrer le match",
    "No matches yet": "Aucun match pour le moment",
    "Delete match": "Supprimer le match",
    "Edit match": "Modifier le match",
    "Delete the match against {opponent}?": "Supprimer le match contre {opponent} ?",
    "No scorers": "Aucun buteur",
    "Unknown player": "Joueur inconnu",
    "Result: {result}": "Résultat : {result}",
    "Formation: {name}": "Formation : {name}",
    "Scorers: {names}": "Buteurs : {names}",
    "Opponent": "Adversaire",
    "Date": "Date",
    "Venue": "Lieu",
    "Dar (Home)": "Domicile",
    "Barra (Away)": "Extérieur",
    "Saved formation": "Formation enregistrée",
    "No saved formation": "Aucune formation enregistrée",
    "Selected formation": "Formation sélectionnée",
    "{name} (match copy)": "{name} (copie du match)",
    "The selected formation is copied into this match.": "La formation sélectionnée est copiée dans ce match.",
    "Result (after match)": "Résultat (après le match)",
    "Tactix goals": "Buts Tactix",
    "Opponent goals": "Buts de l’adversaire",
    "Scorers (your players)": "Buteurs (vos joueurs)",
    "No players available": "Aucun joueur disponible",

    // Players.
    "Squad management": "Gestion de l’effectif",
    "Add Player": "Ajouter un joueur",
    "Edit Player": "Modifier le joueur",
    "Update Player": "Mettre à jour le joueur",
    "Save Player": "Enregistrer le joueur",
    "Delete player": "Supprimer le joueur",
    "Edit player": "Modifier le joueur",
    "Remove {name} from the squad?": "Retirer {name} de l’effectif ?",
    "Jersey Number": "Numéro de maillot",
    "Position": "Position",
    "Player name cannot be blank.": "Le nom du joueur ne peut pas être vide.",
    "Enter a jersey number from 1 to 99.": "Saisissez un numéro de maillot de 1 à 99.",
    "This jersey number is already in use.": "Ce numéro de maillot est déjà utilisé.",

    // Profile.
    "Coach profile": "Profil de l’entraîneur",
    "Frontend-only profile management for now.": "Gestion du profil uniquement côté interface pour le moment.",
    "Save Profile": "Enregistrer le profil",
    "Profile updated locally.": "Profil mis à jour localement.",
    "Logout": "Déconnexion",

    // Training.
    "Training sessions": "Séances d’entraînement",
    "Create Session": "Créer une séance",
    "No training sessions yet": "Aucune séance d’entraînement pour le moment",
    "Delete training session": "Supprimer la séance d’entraînement",
    "Edit session": "Modifier la séance",
    "Delete session": "Supprimer la séance",
    "Delete “{title}”? This action cannot be undone.": "Supprimer « {title} » ? Cette action est irréversible.",
    "{focus} • {date}": "{focus} • {date}",
    "{focus} • {date} • {duration} min": "{focus} • {date} • {duration} min",
    "Edit Training Session": "Modifier la séance d’entraînement",
    "Add Training Session": "Ajouter une séance d’entraînement",
    "Title": "Titre",
    "Focus area": "Domaine de travail",
    "Duration (minutes)": "Durée (minutes)",
    "Description (optional)": "Description (facultative)",
    "Update Session": "Mettre à jour la séance",
    "This field is required": "Ce champ est obligatoire",
    "Enter a positive duration": "Saisissez une durée positive",

    // Formation board.
    "Interactive tactical board": "Tableau tactique interactif",
    "Switch between saved tactical setups, long-press starters to swap slots, and save polished variants for different match plans.": "Changez de configuration tactique, maintenez un titularisé pour échanger les postes et enregistrez des variantes pour vos plans de match.",
    "Shape {scheme}": "Système {scheme}",
    "{count} saved setups": "{count} configurations enregistrées",
    "Selected: {name}": "Sélectionné : {name}",
    "Save Setup": "Enregistrer la configuration",
    "Reset Active Layout": "Réinitialiser la disposition active",
    "Add Opponent": "Ajouter un adversaire",
    "Saved formations": "Formations enregistrées",
    "Tap to switch": "Toucher pour changer",
    "Save current setup": "Enregistrer la configuration actuelle",
    "Setup name": "Nom de la configuration",
    "e.g. High Press Variant": "ex. Variante de pressing haut",
    "{name} Copy": "{name} (copie)",
    "Unassigned": "Non assigné",
    "Opponent players": "Joueurs adverses",
    "{count} markers": "{count} marqueurs",
    "Drag on pitch • x: {x} • y: {y}": "Glisser sur le terrain • x : {x} • y : {y}",
    "Remove opponent": "Retirer l’adversaire",

    // Bench and instructions.
    "Bench players": "Joueurs sur le banc",
    "Tap a player then tap a pitch marker, or drag onto the field. Long-press starters on the pitch to swap them.": "Touchez un joueur puis un marqueur sur le terrain, ou faites-le glisser. Maintenez un titularisé pour l’échanger.",
    "All players are currently assigned to the pitch.": "Tous les joueurs sont actuellement sur le terrain.",
    "Tap a player marker to view instructions, then drag it on the pitch to refine its tactical location.": "Touchez un marqueur pour voir les instructions, puis faites-le glisser pour préciser son emplacement tactique.",
    "Instruction panel": "Panneau d’instructions",
    "Position: {label}": "Position : {label}",
    "Player: {name}": "Joueur : {name}",
    "Quick instructions": "Instructions rapides",
    "Stay Back": "Rester en retrait",
    "Overlap": "Chevauchement",
    "Press High": "Pressing haut",
    "Mark Opponent": "Marquer l’adversaire",
    "Cover Center": "Couvrir le centre",
    "Tactical instructions": "Instructions tactiques",
    "Stay Back, Press High, Mark Opponent... ": "Rester en retrait, Pressing haut, Marquer l’adversaire... ",
    "Send player to bench": "Envoyer le joueur sur le banc",

    // Match and player validation.
    "Opponent name cannot be blank.": "Le nom de l’adversaire ne peut pas être vide.",
    "Score cannot be negative.": "Le score ne peut pas être négatif.",

    // Built-in sample content and tactical labels.
    "Empty": "Vide",
    "No formation": "Aucune formation",
    "High Press Drill": "Exercice de pressing haut",
    "Pressing": "Pressing",
    "Compact block work with quick recovery runs.": "Travail en bloc compact avec des courses de récupération rapides.",
    "Transition Waves": "Vagues de transition",
    "Transitions": "Transitions",
    "Fast attacking transitions from midfield overloads.": "Transitions offensives rapides depuis des surcharges au milieu de terrain.",
    "GK": "Gardien",
    "LB": "Latéral gauche",
    "CB": "Défenseur central",
    "RB": "Latéral droit",
    "DM": "Milieu défensif",
    "CM": "Milieu central",
    "AM": "Milieu offensif",
    "LW": "Ailier gauche",
    "RW": "Ailier droit",
    "ST": "Attaquant",
    "LWB": "Latéral gauche",
    "RWB": "Latéral droit",
  };
}

extension LocalizedString on String {
  String tr(
    BuildContext context, [
    Map<String, String> arguments = const <String, String>{},
  ]) {
    return AppStrings.of(context).translate(this, arguments);
  }
}
