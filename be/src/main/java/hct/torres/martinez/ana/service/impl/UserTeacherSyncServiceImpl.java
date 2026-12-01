package pe.edu.vallegrande.vgmsgestionacademica.service.impl;
import pe.edu.vallegrande.vgmsgestionacademica.util.EntityStatus;

import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;
import pe.edu.vallegrande.vgmsgestionacademica.model.Teacher;
import pe.edu.vallegrande.vgmsgestionacademica.model.User;
import pe.edu.vallegrande.vgmsgestionacademica.repository.UserRepository;
import pe.edu.vallegrande.vgmsgestionacademica.service.UserTeacherSyncService;

/**
 * Keeps the User account for a Teacher in sync with the Teacher entity.
 * Extracted from TeacherServiceImpl to give each class a single responsibility:
 * TeacherServiceImpl manages the Teacher lifecycle; this service manages the
 * corresponding User account.
 */
@Service
@Transactional
@RequiredArgsConstructor
public class UserTeacherSyncServiceImpl implements UserTeacherSyncService {

    private final UserRepository userRepo;

    @Override
    public void synchronize(Teacher p) {
        // The initial password is derived from the email prefix (before @) so that
        // a User account can be created immediately when a teacher is registered,
        // without requiring a separate password-setup step. The teacher then
        // authenticates via email + DNI through LoginServiceImpl, not this password.
        String email = p.getEmail();
        String password = email.contains("@") ? email.substring(0, email.indexOf("@")) : email;
        userRepo.findByUsername(email).ifPresentOrElse(
            u -> updateExisting(u, p),
            () -> createNew(email, password, p)
        );
    }

    @Override
    public void updateUsername(String previousEmail, Teacher p) {
        if (StringUtils.hasText(previousEmail) && !previousEmail.equals(p.getEmail())) {
            userRepo.findByUsername(previousEmail).ifPresent(u -> {
                u.setUsername(p.getEmail());
                u.setPassword(p.getEmail());
                u.setFirstName(p.getFirstName());
                u.setLastName(p.getLastName());
                u.setEmail(p.getEmail());
                userRepo.save(u);
            });
        } else {
            synchronize(p);
        }
    }

    @Override
    public void deactivate(Teacher p) {
        if (!StringUtils.hasText(p.getEmail())) return;
        userRepo.findByUsername(p.getEmail())
                .ifPresent(u -> { u.setActive(false); userRepo.save(u); });
    }

    @Override
    public void reactivate(Teacher p) {
        if (!StringUtils.hasText(p.getEmail())) return;
        userRepo.findByUsername(p.getEmail())
                .ifPresent(u -> { u.setActive(true); userRepo.save(u); });
    }

    private void updateExisting(User u, Teacher p) {
        u.setFirstName(p.getFirstName());
        u.setLastName(p.getLastName());
        u.setEmail(p.getEmail());
        u.setActive(true);
        userRepo.save(u);
    }

    private void createNew(String email, String password, Teacher p) {
        User u = new User();
        u.setUsername(email);
        u.setPassword(password);
        u.setFirstName(p.getFirstName());
        u.setLastName(p.getLastName());
        u.setEmail(email);
        u.setRole(EntityStatus.ROLE_TEACHER);
        u.setActive(true);
        userRepo.save(u);
    }
}
