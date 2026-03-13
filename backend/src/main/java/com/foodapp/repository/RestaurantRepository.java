package com.foodapp.repository;

import com.foodapp.entity.Restaurant;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface RestaurantRepository extends JpaRepository<Restaurant, Long> {
    List<Restaurant> findByCityIgnoreCaseAndIsActiveTrue(String city);

    List<Restaurant> findByIsActiveTrue();

    @Query("SELECT r FROM Restaurant r WHERE r.isActive = true AND " +
            "LOWER(r.name) LIKE LOWER(CONCAT('%', :query, '%'))")
    List<Restaurant> searchByName(@Param("query") String query);

    @Query("SELECT r FROM Restaurant r JOIN r.categories c WHERE c.id = :categoryId AND r.isActive = true")
    List<Restaurant> findByCategoryId(@Param("categoryId") Long categoryId);
}
