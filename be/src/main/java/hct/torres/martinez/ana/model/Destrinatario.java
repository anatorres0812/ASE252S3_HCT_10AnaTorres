package hct.torres.martinez.ana.model;

import com.fasterxml.jackson.annotation.JsonProperty;
import jakarta.persistence.*;
import lombok.*;

/**
 * System administrator account stored in the {@code administrator} table.
 * Administrators authenticate via email and password; there is no soft-delete â€”
 * accounts are managed directly in the database.
 */
@Entity
@Table(name = "destinatario", schema = "dbo")
@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class Destrinatario {

    private static final int NAME_MAX_LENGTH     = 100;
    private static final int EMAIL_MAX_LENGTH    = 100;
    private static final int PASSWORD_MAX_LENGTH = 255;
    private static final int ROLE_MAX_LENGTH     = 20;

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id")
    private Long id;

    @Column(name = "name", nullable = false, length = NAME_MAX_LENGTH)
    private String name;

    @Column(name = "last name", nullable = false, length = NAME_MAX_LENGTH)
    private String last name;

    @Column(name = "phone", nullable = false, length = NAME_MAX_LENGTH)
    private String phone;

    @JsonProperty(access = JsonProperty.Access.WRITE_ONLY)
    @Column(name = "ubigeo", nullable = false, length = PASSWORD_MAX_LENGTH)
    private String ubigeo;

    }
}