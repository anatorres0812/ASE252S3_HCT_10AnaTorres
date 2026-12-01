package hct.torres.martinez.ana.repository;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.Optional;

@Repository
/**
 * Persistence for {@link Administrator} accounts.
 */public interface VerificadorRepository
        extends JpaRepository<Verificador, Long> {

    Optional<VerificadorRepository> findByEmail(String email);
}