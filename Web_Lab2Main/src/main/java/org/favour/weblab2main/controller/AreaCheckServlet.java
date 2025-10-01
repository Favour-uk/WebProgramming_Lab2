package org.favour.weblab2main.controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import org.favour.weblab2main.model.PointBean; // Import the Model class
import java.io.IOException;
import java.util.LinkedList;
import java.util.List;

@WebServlet(name = "AreaCheckServlet", value = "/area-check")
public class AreaCheckServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        // Get the current HTTP session for storing results
        HttpSession session = request.getSession();

        try {
            // 1. Validation and Parsing
            double x = Double.parseDouble(request.getParameter("x"));
            double y = Double.parseDouble(request.getParameter("y"));
            double r = Double.parseDouble(request.getParameter("r"));

            // Basic server-side validation against expected ranges (matching client-side constraints)
            // x: [-5, 5], r: (0, 5]
            if (r <= 0 || r > 5 || x < -5 || x > 5) {
                // If validation fails on server, redirect back to the entry point (ControllerServlet)
                response.sendRedirect(request.getContextPath() + "/controller");
                return;
            }

            // 2. Create Model, Set Data, and Execute Logic
            PointBean point = new PointBean();
            point.setX(x);
            point.setY(y);
            point.setR(r);
            point.checkHit(); // Executes the area calculation logic

            // 3. Store Result (List<PointBean>) in the HTTP Session
            // Retrieve the existing list from the session
            List<PointBean> results = (List<PointBean>) session.getAttribute("results");

            if (results == null) {
                // Initialize the list if it doesn't exist yet (first time)
                results = new LinkedList<>();
                session.setAttribute("results", results); // Store the initialized list back into the session
            }

            results.add(0, point); // Add the newest result to the front of the list

            // 4. Forward to the View (index.jsp) to display updated results
            // The index.jsp will now read the updated "results" list from the session scope.
            getServletContext().getRequestDispatcher("/index.jsp").forward(request, response);

        } catch (NumberFormatException e) {
            // Handle invalid input (e.g., non-numeric data passed for coordinates)
            System.err.println("Invalid input data: " + e.getMessage());
            response.sendRedirect(request.getContextPath() + "/controller");
        }
    }
}
