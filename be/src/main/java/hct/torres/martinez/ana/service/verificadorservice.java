package hct.torres.martinez.ana.service;

import hct.torres.martinez.ana.repository.Verificador;
import java.util.List;
import java.util.Optional;

/**
 * Competency lifecycle operations.
 * Competencies belong to a course and an education level; the service exposes
 * filtered queries by both dimensions to support the grade-book view.
 */
public interface VerificadorService {
    List<Verificador> findAll();
    List<Verificador> findAllActive();
    List<Verificador> findByCourse(Long courseId);
    List<Verificador> findByLevel(String level);
    List<Verificador> findByCourseAndLevel(Long courseId, String level);
    Optional<Verificador> findById(Long id);
    Verificador save(Verificador request);
    Optional<Verificador> update(Long id, Verificador request);
    Optional<Verificador> delete(Long id);
    Optional<Verificador> restore(Long id);
    List<Verificador> findAllDeleted();
}