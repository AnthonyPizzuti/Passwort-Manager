class Account {
  final String name;      // z.B. Sparkasse
  final String email;     // Deine E-Mail
  final String id;        // Nutzername oder ID
  final String nummer;    // Telefonnummer (optional)
  final String passwort;  // Das Passwort

  Account({
    required this.name,
    required this.email,
    required this.id,
    required this.nummer,
    required this.passwort,
  });
}