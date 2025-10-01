package org.favour.weblab2main.controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;

// This is the single entry point for all application requests
// It maps to the URL pattern /controller
@WebServlet(name = "ControllerServlet", value = "/controller")
public class ControllerServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {

        // 1. Check for the "clear" action requested by the "Start New Session" link
        String action = request.getParameter("action");
        if ("clear".equals(action)) {
            // Remove the stored results list from the session
            request.getSession().removeAttribute("results");

            // Forward back to the main JSP page to display the cleared state
            getServletContext().getRequestDispatcher("/index.jsp").forward(request, response);
            return;
        }

        // 2. Check for required coordinate parameters (x, y, r) for a point check
        String xParam = request.getParameter("x");
        String yParam = request.getParameter("y");
        String rParam = request.getParameter("r");

        if (xParam != null && yParam != null && rParam != null) {
            // Parameters found -> delegate request to AreaCheckServlet for validation and calculation
            getServletContext().getRequestDispatcher("/area-check").forward(request, response);
        } else {
            // No parameters -> delegate to the JSP to display the main form and existing results
            // Note: Assuming your main JSP file is named 'area_plot.jsp' based on our file history.
            getServletContext().getRequestDispatcher("/index.jsp").forward(request, response);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        // Forward POST requests to GET handler as all logic seems to be handled via GET in this lab
        doGet(request, response);
    }
}
