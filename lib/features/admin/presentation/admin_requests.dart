enum AdminRequestCategory {
  shelters('Refugio', [
    (id: 'huellas', applicant: 'Elena Rojas', subject: 'Refugio Huellas'),
    (id: 'patitas', applicant: 'Mateo Salas', subject: 'Casa Patitas'),
    (id: 'casa-animal', applicant: 'Sofía Vera', subject: 'Casa Animal'),
  ]),
  adoptions('Mascota', [
    (id: 'yali', applicant: 'Lucía Méndez', subject: 'Yali'),
    (id: 'croqueta', applicant: 'Diego Ramos', subject: 'Croqueta'),
    (id: 'luna', applicant: 'Ana Flores', subject: 'Luna'),
  ]);

  const AdminRequestCategory(this.subjectLabel, this.requests);

  final String subjectLabel;
  final List<AdminRequest> requests;
}

typedef AdminRequest = ({String id, String applicant, String subject});
