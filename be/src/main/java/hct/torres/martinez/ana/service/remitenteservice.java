package hct.torres.martinez.ana.service;

import hct.torres.martinez.ana.repository.Verificador;
import java.util.List;
import java.util.Optional;

/**
 * Competency lifecycle operations.
 * Competencies belong to a course and an education level; the service exposes
 * filtered queries by both dimensions to support the grade-book view.
 */
public interface RemitenteService {
    List<Remitente> findAll();
    List<Remitente> findAllActive();
    List<Remitente> findByCourse(Long courseId);
    List<Remitente> findByLevel(String level);
    List<Remitente> findByCourseAndLevel(Long courseId, String level);
    Optional<Remitente> findById(Long id);
    Remitente save(Verificador request);
    Optional<Remitente> update(Long id, Verificador request);
    Optional<Remitente> delete(Long id);
    Optional<Remitente> restore(Long id);
    List<Remitente> findAllDeleted();
}