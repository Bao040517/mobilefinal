package com.blockgame.repository;

import com.blockgame.entity.Player;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.Optional;

public interface PlayerRepository extends JpaRepository<Player, Long> {
    Optional<Player> findByNickname(String nickname);

    boolean existsByNickname(String nickname);

    long count();
}
