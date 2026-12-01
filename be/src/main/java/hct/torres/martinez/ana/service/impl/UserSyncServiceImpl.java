package pe.edu.vallegrande.vgmsgestionacademica.service.impl;

import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import pe.edu.vallegrande.vgmsgestionacademica.model.Student;
import pe.edu.vallegrande.vgmsgestionacademica.model.Teacher;
import pe.edu.vallegrande.vgmsgestionacademica.model.User;
import pe.edu.vallegrande.vgmsgestionacademica.repository.StudentRepository;
import pe.edu.vallegrande.vgmsgestionacademica.repository.TeacherRepository;
import pe.edu.vallegrande.vgmsgestionacademica.repository.UserRepository;
import pe.edu.vallegrande.vgmsgestionacademica.service.UserSyncService;
import pe.edu.vallegrande.vgmsgestionacademica.util.EntityStatus;

import java.util.HashMap;
import java.util.Map;

/**
 * Creates or updates User accounts to match the current Student and Teacher records.
 * Extracted from UserServiceImpl so each class has a single reason to change:
 * UserServiceImpl manages the User lifecycle; this service manages bulk sync.
 */
@Service
@Transactional
@RequiredArgsConstructor
public class UserSyncServiceImpl implements UserSyncService {

    private static final int IDX_CREATED = 0;
    private static final int IDX_UPDATED = 1;
    private static final int COUNTER_SIZE = 2;

    private final UserRepository    userRepository;
    private final StudentRepository studentRepository;
    private final TeacherRepository teacherRepository;

    @Override
    public Map<String, Object> synchronize() {
        int[] syncCounters = new int[COUNTER_SIZE];

        studentRepository.findAll().forEach(student -> {
            String documentNumber = student.getDocumentNumber();
            if (documentNumber != null && !documentNumber.isBlank()) {
                syncStudent(student, documentNumber, syncCounters);
            }
        });

        teacherRepository.findByStatusNot(EntityStatus.DELETED).forEach(teacher -> {
            String email = teacher.getEmail();
            if (email != null && !email.isBlank()) {
                syncTeacher(teacher, email, syncCounters);
            }
        });

        Map<String, Object> result = new HashMap<>();
        result.put("created", syncCounters[IDX_CREATED]);
        result.put("updated", syncCounters[IDX_UPDATED]);
        result.put("message", "Sincronizacion completada: " + syncCounters[IDX_CREATED]
                + " creados, " + syncCounters[IDX_UPDATED] + " actualizados");
        return result;
    }

    private void syncStudent(Student student, String documentNumber, int[] syncCounters) {
        // The student's document number doubles as both username and initial password.
        // This keeps User creation zero-config at enrollment time; the institution
        // controls access by activating or deactivating the Student record.
        boolean active = EntityStatus.ACTIVE.equals(student.getStatus());
        userRepository.findByUsername(documentNumber).ifPresentOrElse(
            user -> {
                user.setFirstName(student.getFirstName());
                user.setLastName(student.getLastName());
                user.setActive(active);
                userRepository.save(user);
                syncCounters[IDX_UPDATED]++;
            },
            () -> {
                User user = new User();
                user.setUsername(documentNumber);
                user.setPassword(documentNumber);
                user.setFirstName(student.getFirstName());
                user.setLastName(student.getLastName());
                user.setEmail("");
                user.setRole(EntityStatus.ROLE_STUDENT);
                user.setActive(active);
                userRepository.save(user);
                syncCounters[IDX_CREATED]++;
            }
        );
    }

    private void syncTeacher(Teacher teacher, String email, int[] syncCounters) {
        // The teacher's initial password is derived from the email prefix (before @).
        // This matches the loginTeacher contract where the teacher authenticates
        // with email + DNI; the email-prefix password is only used by the User table
        // as a fallback for systems that bypass the login service directly.
        String password = email.contains("@") ? email.substring(0, email.indexOf("@")) : email;
        boolean active  = !EntityStatus.INACTIVE.equals(teacher.getStatus());
        userRepository.findByUsername(email).ifPresentOrElse(
            user -> {
                user.setFirstName(teacher.getFirstName());
                user.setLastName(teacher.getLastName());
                user.setEmail(email);
                user.setActive(active);
                userRepository.save(user);
                syncCounters[IDX_UPDATED]++;
            },
            () -> {
                User user = new User();
                user.setUsername(email);
                user.setPassword(password);
                user.setFirstName(teacher.getFirstName());
                user.setLastName(teacher.getLastName());
                user.setEmail(email);
                user.setRole(EntityStatus.ROLE_TEACHER);
                user.setActive(active);
                userRepository.save(user);
                syncCounters[IDX_CREATED]++;
            }
        );
    }
}
