package pe.edu.vallegrande.vgmsgestionacademica.service.impl;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.format.DateTimeParseException;
import java.util.List;
import java.util.Optional;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import pe.edu.vallegrande.vgmsgestionacademica.dto.student.StudentDto;
import pe.edu.vallegrande.vgmsgestionacademica.dto.student.StudentImportResultDto;
import pe.edu.vallegrande.vgmsgestionacademica.dto.student.StudentRequestDto;
import pe.edu.vallegrande.vgmsgestionacademica.exception.DuplicateRecordException;
import pe.edu.vallegrande.vgmsgestionacademica.exception.ResourceNotFoundException;
import pe.edu.vallegrande.vgmsgestionacademica.model.Guardian;
import pe.edu.vallegrande.vgmsgestionacademica.model.Student;
import pe.edu.vallegrande.vgmsgestionacademica.model.StudentGuardian;
import pe.edu.vallegrande.vgmsgestionacademica.repository.GuardianRepository;
import pe.edu.vallegrande.vgmsgestionacademica.repository.StudentGuardianRepository;
import pe.edu.vallegrande.vgmsgestionacademica.repository.StudentRepository;
import pe.edu.vallegrande.vgmsgestionacademica.service.StudentFileService;
import pe.edu.vallegrande.vgmsgestionacademica.service.StudentService;
import pe.edu.vallegrande.vgmsgestionacademica.util.EntityStatus;
import pe.edu.vallegrande.vgmsgestionacademica.util.PersonValidator;

@Service
@Transactional
public class StudentServiceImpl implements StudentService {

    private final StudentRepository studentRepository;
    private final GuardianRepository guardianRepository;
    private final StudentGuardianRepository studentGuardianRepository;
    private final StudentFileService studentFileService;

    public StudentServiceImpl(
            StudentRepository studentRepository,
            GuardianRepository guardianRepository,
            StudentGuardianRepository studentGuardianRepository,
            StudentFileService studentFileService) {

        this.studentRepository = studentRepository;
        this.guardianRepository = guardianRepository;
        this.studentGuardianRepository = studentGuardianRepository;
        this.studentFileService = studentFileService;
    }

    // =========================================================
    // MÉTODOS BASADOS EN LA ENTIDAD STUDENT
    // =========================================================

    @Override
    public List<Student> list() {
        return studentRepository.findAll();
    }

    @Override
    public Student findEntityById(Long id) {
        return studentRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException(
                        "Estudiante no encontrado con id: " + id));
    }

    @Override
    public Student update(Long id, Student updatedStudent) {

        Student current = findEntityById(id);

        if (EntityStatus.DELETED.equals(current.getStatus())) {
            throw new IllegalStateException(
                    "No puedes editar un estudiante eliminado.");
        }

        if (updatedStudent.getStudentCode() != null
                && !updatedStudent.getStudentCode().isBlank()) {

            String code = updatedStudent.getStudentCode().trim();
            validateCode(code, id);
            current.setStudentCode(code);
        }

        current.setFirstName(updatedStudent.getFirstName().trim());
        current.setLastName(updatedStudent.getLastName().trim());
        current.setDocumentType(updatedStudent.getDocumentType());
        current.setDocumentNumber(updatedStudent.getDocumentNumber());
        current.setBirthDate(updatedStudent.getBirthDate());
        current.setGender(updatedStudent.getGender());

        return studentRepository.save(current);
    }

    // =========================================================
    // MAPEAR ESTUDIANTE CON SU APODERADO PRINCIPAL
    // =========================================================

    private StudentDto toDto(Student student) {
        StudentDto dto = StudentDto.from(student);

        if (student == null || student.getId() == null) {
            return dto;
        }

        StudentGuardian vinculo = studentGuardianRepository
                .findByStudent_Id(student.getId())
                .stream()
                .sorted((a, b) -> Boolean.compare(
                        !Boolean.TRUE.equals(a.getPrimary()),
                        !Boolean.TRUE.equals(b.getPrimary())
                ))
                .findFirst()
                .orElse(null);

        if (vinculo == null || vinculo.getGuardian() == null) {
            return dto;
        }

        Guardian guardian = vinculo.getGuardian();

        dto.setGuardianDocumentNumber(guardian.getDocumentNumber());
        dto.setGuardianFirstName(guardian.getFirstName());
        dto.setGuardianLastName(guardian.getLastName());
        dto.setGuardianName(
                (guardian.getFirstName() + " " + guardian.getLastName()).trim()
        );
        dto.setGuardianPhone(guardian.getPhone());
        dto.setGuardianRelation(vinculo.getRelationship());

        return dto;
    }

    // =========================================================
    // CONSULTAS DTO
    // =========================================================

    @Override
    public List<StudentDto> findAll() {
        return studentRepository.findAll().stream()
                .filter(student ->
                        !EntityStatus.DELETED.equals(student.getStatus()))
                .map(this::toDto)
                .toList();
    }

    @Override
    public List<StudentDto> findAllActive() {
        return studentRepository.findByStatus(EntityStatus.ACTIVE)
                .stream()
                .map(this::toDto)
                .toList();
    }

    @Override
    public List<StudentDto> findAllInactive() {
        return studentRepository.findByStatus(EntityStatus.INACTIVE)
                .stream()
                .map(this::toDto)
                .toList();
    }

    @Override
    public List<StudentDto> findAllDeleted() {
        return studentRepository.findByStatus(EntityStatus.DELETED)
                .stream()
                .map(this::toDto)
                .toList();
    }

    @Override
    public Optional<StudentDto> findById(Long id) {
        return studentRepository.findById(id)
                .map(this::toDto);
    }

    // =========================================================
    // REGISTRAR ESTUDIANTE Y APODERADO
    // =========================================================

    @Override
    public StudentDto save(StudentRequestDto request) {

        System.out.println("========== DEBUG STUDENT SERVICE ==========");

        if (request == null) {
            System.out.println("REQUEST RECIBIDO: NULL");
            throw new IllegalArgumentException(
                    "Los datos del estudiante son obligatorios.");
        }

        System.out.println(
                "StudentCode recibido: [" + request.getStudentCode() + "]");
        System.out.println(
                "DocumentNumber recibido: [" + request.getDocumentNumber() + "]");
        System.out.println("===========================================");

        validateRequest(request);

        // Obtener y validar el código antes de validar la entidad Student.
        // PersonValidator.validateStudentFields() también puede comprobar
        // studentCode, por eso debe asignarse antes de ejecutar esa validación.
        String code = request.getStudentCode().trim();
        validateCode(code, null);

        Student student = new Student();

        applyStudentData(student, request);

        student.setStudentCode(code);
        student.setStatus(EntityStatus.ACTIVE);

        // Validar cuando todos los campos requeridos ya están asignados.
        validateData(student);

        // 1. Guardar estudiante
        Student savedStudent = studentRepository.save(student);

        // 2. Buscar o registrar apoderado
        Guardian guardian = findOrCreateGuardian(request);

        // 3. Relacionar estudiante con apoderado
        createStudentGuardianRelationship(
                savedStudent,
                guardian,
                request.getGuardianRelationship()
        );

        // Conservar estos datos en la respuesta inmediata.
        // Son campos transitorios de Student, no columnas de dbo.student.
        savedStudent.setGuardianName(
                guardian.getFirstName() + " " + guardian.getLastName()
        );
        savedStudent.setGuardianPhone(guardian.getPhone());
        savedStudent.setGuardianRelation(
                request.getGuardianRelationship()
        );

        return toDto(savedStudent);
    }

    // =========================================================
    // ACTUALIZAR ESTUDIANTE
    // =========================================================

    @Override
    public Optional<StudentDto> update(
            Long id,
            StudentRequestDto request) {

        return studentRepository.findById(id).map(current -> {

            if (EntityStatus.DELETED.equals(current.getStatus())) {
                throw new IllegalStateException(
                        "No puedes editar un estudiante eliminado.");
            }

            applyStudentData(current, request);

            validateData(current);

            if (request.getStudentCode() != null
                    && !request.getStudentCode().isBlank()) {

                String code = request.getStudentCode().trim();
                validateCode(code, id);
                current.setStudentCode(code);
            }

            Student savedStudent = studentRepository.save(current);

            // Si se enviaron los datos del apoderado, actualizar
            // o crear el vínculo correspondiente.
            if (hasGuardianData(request)) {

                validateGuardianData(request);

                Guardian guardian = findOrCreateGuardian(request);

                createStudentGuardianRelationship(
                        savedStudent,
                        guardian,
                        request.getGuardianRelationship()
                );

                savedStudent.setGuardianName(
                        guardian.getFirstName() + " "
                                + guardian.getLastName()
                );
                savedStudent.setGuardianPhone(guardian.getPhone());
                savedStudent.setGuardianRelation(
                        request.getGuardianRelationship()
                );
            }

            return toDto(savedStudent);
        });
    }

    // =========================================================
    // ELIMINAR ESTUDIANTE
    // =========================================================

    @Override
    public Optional<StudentDto> delete(Long id) {

        return studentRepository.findById(id).map(student -> {

            if (EntityStatus.DELETED.equals(student.getStatus())) {
                throw new IllegalStateException(
                        "El estudiante ya está eliminado.");
            }

            student.setStatus(EntityStatus.DELETED);
            student.setDeletedAt(LocalDateTime.now());

            return toDto(studentRepository.save(student));
        });
    }

    // =========================================================
    // RESTAURAR ESTUDIANTE
    // =========================================================

    @Override
    public Optional<StudentDto> restore(Long id) {

        return studentRepository.findById(id).map(student -> {

            if (!EntityStatus.DELETED.equals(student.getStatus())) {
                throw new IllegalStateException(
                        "El estudiante no está eliminado.");
            }

            student.setStatus(EntityStatus.ACTIVE);
            student.setDeletedAt(null);
            student.setRestoredAt(LocalDateTime.now());

            return toDto(studentRepository.save(student));
        });
    }

    // =========================================================
    // BUSCAR O REGISTRAR APODERADO
    // =========================================================

    private Guardian findOrCreateGuardian(StudentRequestDto request) {

        String documentNumber =
                request.getGuardianDocumentNumber().trim();

        Optional<Guardian> existing =
                guardianRepository.findByDocumentNumber(documentNumber);

        if (existing.isPresent()) {

            Guardian guardian = existing.get();

            guardian.setDocumentType(
                    request.getGuardianDocumentType().trim()
            );
            guardian.setFirstName(
                    request.getGuardianFirstName().trim()
            );
            guardian.setLastName(
                    request.getGuardianLastName().trim()
            );
            guardian.setPhone(
                    request.getGuardianPhone().trim()
            );
            guardian.setEmail(
                    clean(request.getGuardianEmail())
            );

            return guardianRepository.save(guardian);
        }

        Guardian guardian = new Guardian();

        guardian.setDocumentType(
                request.getGuardianDocumentType().trim()
        );
        guardian.setDocumentNumber(documentNumber);
        guardian.setFirstName(
                request.getGuardianFirstName().trim()
        );
        guardian.setLastName(
                request.getGuardianLastName().trim()
        );
        guardian.setPhone(
                request.getGuardianPhone().trim()
        );
        guardian.setEmail(
                clean(request.getGuardianEmail())
        );

        return guardianRepository.save(guardian);
    }

    // =========================================================
    // RELACIONAR ESTUDIANTE CON APODERADO
    // =========================================================

    private void createStudentGuardianRelationship(
            Student student,
            Guardian guardian,
            String relationship) {

        boolean exists =
                studentGuardianRepository
                        .existsByStudent_IdAndGuardian_Id(
                                student.getId(),
                                guardian.getId()
                        );

        if (exists) {
            return;
        }

        StudentGuardian relation = new StudentGuardian();

        relation.setStudent(student);
        relation.setGuardian(guardian);
        relation.setRelationship(relationship.trim());
        relation.setPrimary(Boolean.TRUE);

        studentGuardianRepository.save(relation);
    }

    // =========================================================
    // APLICAR DATOS DEL ESTUDIANTE
    // =========================================================

    private void applyStudentData(
            Student student,
            StudentRequestDto request) {

        student.setDocumentType(request.getDocumentType().trim());
        student.setDocumentNumber(request.getDocumentNumber().trim());
        student.setFirstName(request.getFirstName().trim());
        student.setLastName(request.getLastName().trim());

        try {
            student.setBirthDate(LocalDate.parse(
                    request.getBirthDate().trim()
            ));
        } catch (DateTimeParseException ex) {
            throw new IllegalArgumentException(
                    "La fecha de nacimiento debe tener formato yyyy-MM-dd."
            );
        }

        student.setGender(clean(request.getGender()));
    }

    // =========================================================
    // VALIDACIONES
    // =========================================================

    private void validateRequest(StudentRequestDto request) {

        if (request == null) {
            throw new IllegalArgumentException(
                    "Los datos del estudiante son obligatorios.");
        }

        if (isBlank(request.getStudentCode())) {
            throw new IllegalArgumentException(
                    "El código del estudiante es obligatorio.");
        }

        if (isBlank(request.getDocumentType())
                || isBlank(request.getDocumentNumber())
                || isBlank(request.getFirstName())
                || isBlank(request.getLastName())
                || isBlank(request.getBirthDate())) {

            throw new IllegalArgumentException(
                    "Completa todos los datos obligatorios del estudiante.");
        }

        validateGuardianData(request);
    }

    private void validateGuardianData(StudentRequestDto request) {

        if (isBlank(request.getGuardianDocumentType())
                || isBlank(request.getGuardianDocumentNumber())
                || isBlank(request.getGuardianFirstName())
                || isBlank(request.getGuardianLastName())
                || isBlank(request.getGuardianPhone())
                || isBlank(request.getGuardianRelationship())) {

            throw new IllegalArgumentException(
                    "Completa tipo y número de documento, nombres, "
                    + "apellidos, teléfono y parentesco del apoderado.");
        }
    }

    private boolean hasGuardianData(StudentRequestDto request) {
        return request.getGuardianDocumentNumber() != null
                && !request.getGuardianDocumentNumber().isBlank();
    }

    private void validateData(Student student) {
        PersonValidator.validateStudentFields(student);
    }

    private void validateCode(String code, Long currentId) {

        if (isBlank(code)) {
            throw new IllegalArgumentException(
                    "El código del estudiante es obligatorio.");
        }

        boolean exists = currentId == null
                ? studentRepository.existsByStudentCode(code)
                : studentRepository.existsByStudentCodeAndIdNot(
                        code, currentId);

        if (exists) {
            throw new DuplicateRecordException(
                    "El código del estudiante ya está registrado.");
        }
    }

    private boolean isBlank(String value) {
        return value == null || value.isBlank();
    }

    private String clean(String value) {
        return value == null || value.isBlank()
                ? null
                : value.trim();
    }

    // =========================================================
    // IMPORTAR Y EXPORTAR ARCHIVOS
    // =========================================================

    @Override
    public StudentImportResultDto importFile(MultipartFile file) {
        return studentFileService.importFile(file);
    }

    @Override
    public byte[] generateImportTemplate() {
        return studentFileService.generateImportTemplate();
    }

    @Override
    public byte[] exportExcel() {
        return studentFileService.exportExcel();
    }

    @Override
    public byte[] exportPdf() {
        return studentFileService.exportPdf();
    }
}