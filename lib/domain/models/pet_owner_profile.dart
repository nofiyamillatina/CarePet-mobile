class PetOwnerProfile {
  const PetOwnerProfile({
    this.name = '',
    this.email = '',
    this.whatsappNumber = '',
    this.address = '',
  });

  final String name;
  final String email;
  final String whatsappNumber;
  final String address;

  Map<String, dynamic> toMap() => {
    'name': name,
    'email': email,
    'whatsapp_number': whatsappNumber,
    'address': address,
  };
}
