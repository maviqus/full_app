class UserEntity {
  final String id;
  final String? displayName;
  final String? email;
  final String? photoURL;
  final bool isAnonymous;

  const UserEntity({
    required this.id,
    this.displayName,
    this.email,
    this.photoURL,
    this.isAnonymous = false,
  });


  
}


// equatable
