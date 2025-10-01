package org.favour.weblab2main.model;

import java.io.Serializable;
import java.text.SimpleDateFormat;
import java.util.Date;

/**
 * Model class representing a point check.
 * Handles the business logic for determining if a point is within the area.
 */
public class PointBean implements Serializable {

    private double x;
    private double y;
    private double r;
    private boolean hit;
    private String currentTime;
    private static final SimpleDateFormat DATE_FORMAT = new SimpleDateFormat("HH:mm:ss dd.MM.yyyy");

    // Default constructor
    public PointBean() {
        this.currentTime = DATE_FORMAT.format(new Date());
    }

    /**
     * Executes the main business logic to determine if (x, y) is inside the area
     * defined by R.
     * The target area consists of three regions based on the latest clarification:
     * 1. Quadrant I (Top-Right): Rectangle (0 <= x <= R, 0 <= y <= R/2)
     * 2. Quadrant II (Top-Left): Right Triangle (Vertices: (0, 0), (0, R), (-R/2, 0))
     * 3. Quadrant III (Bottom-Left): Quarter Circle (Center: (0, 0), Radius: R/2)
     */
    public void checkHit() {
        // Defensive check: R must be positive for the geometry to make sense.
        if (r <= 0) {
            this.hit = false;
            return;
        }

        // Pre-calculate R/2
        final double rHalf = r / 2.0;
        final double rHalfSquared = rHalf * rHalf;

        // 1. Quadrant I: Rectangle (x in [0, R], y in [0, R/2])
        boolean isHitQ1 = (x >= 0 && y >= 0 && x <= r && y <= rHalf);

        // 2. Quadrant II: Right Triangle (x <= 0, y >= 0, and below the line y = 2x + R)
        // Check for x <= 0, y >= 0, and (y - R) <= 2x
        boolean isHitQ2 = (x <= 0 && y >= 0 && (y - r) <= (2.0 * x));

        // 3. Quadrant III: Quarter Circle (Center: (0, 0), Radius: R/2)
        // Condition: x <= 0 AND y <= 0 AND distance from origin squared <= (R/2)^2
        double distanceSquared = x * x + y * y;

        boolean isHitQ3 = (x <= 0 && y <= 0 && distanceSquared <= rHalfSquared);

        // The point is hit if it falls within any of the defined areas
        this.hit = isHitQ1 || isHitQ2 || isHitQ3;
    }

    // --- Getters and Setters (Standard boilerplate) ---

    public double getX() {
        return x;
    }

    public void setX(double x) {
        this.x = x;
    }

    public double getY() {
        return y;
    }

    public void setY(double y) {
        this.y = y;
    }

    public double getR() {
        return r;
    }

    public void setR(double r) {
        this.r = r;
    }

    public boolean isHit() {
        return hit;
    }

    public String getResult() {
        return hit ? "Hit" : "Miss";
    }

    public String getCurrentTime() {
        return currentTime;
    }
}
