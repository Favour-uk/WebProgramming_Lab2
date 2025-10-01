<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<html>
<head>
    <title>Web Lab 2 - Dynamic Area Check</title>

    <style>
        /* --- CUSTOM DARK THEME STYLES --- */
        :root {
            --color-dark-bg: #22242b; /* Deep Charcoal Blue-Black */
            --color-card-bg: #2c3038; /* Lighter Card Background */
            --color-text-light: #ecf0f1;
            --color-accent-orange: #f47b2c; /* Vibrant Orange */
            --color-accent-blue-area: #285a8f; /* Rich Dark Blue for Graph Area */
            --color-error-red: #e74c3c;
            --color-success-green: #27ae60;
        }

        /* General Layout and Styling */
        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background-color: var(--color-dark-bg);
            color: var(--color-text-light);
            margin: 0;
            padding: 0;
        }
        .header {
            background-color: var(--color-card-bg);
            color: white;
            padding: 20px;
            text-align: center;
            box-shadow: 0 4px 10px rgba(0, 0, 0, 0.5);
            border-bottom: 2px solid var(--color-accent-orange);
        }
        .main-container {
            display: flex;
            max-width: 1200px;
            margin: 30px auto;
            gap: 30px;
            padding: 0 20px;
        }
        .input-section, .results-section {
            flex: 1;
            background: var(--color-card-bg);
            padding: 30px;
            border-radius: 12px;
            box-shadow: 0 8px 20px rgba(0, 0, 0, 0.4);
        }
        h2 {
            color: var(--color-accent-orange);
            border-bottom: 2px solid #444;
            padding-bottom: 10px;
            margin-top: 0;
        }

        /* Canvas and Graph */
        #graph-container {
            display: flex;
            justify-content: center;
            align-items: center;
            margin-bottom: 20px;
        }
        #graph {
            background-color: #3e4451; /* Clearly different dark background for canvas itself */
            border: 1px solid #555;
            border-radius: 8px;
            cursor: pointer;
            box-shadow: inset 0 0 10px rgba(0, 0, 0, 0.5);
        }

        /* Form Styling */
        form label {
            display: block;
            margin-top: 15px;
            font-weight: bold;
            color: var(--color-text-light);
        }
        input[type="text"], select {
            width: 100%;
            padding: 10px;
            margin-top: 5px;
            border: 1px solid #555;
            border-radius: 6px;
            box-sizing: border-box;
            background-color: #3e4451;
            color: var(--color-text-light);
        }
        select option {
            background-color: #3e4451;
            color: var(--color-text-light);
        }
        .radio-group label {
            display: inline-block;
            margin-right: 15px;
            font-weight: normal;
        }
        /* Radio buttons and labels styling */
        .radio-group input[type="radio"] {
            margin-right: 5px;
        }

        input[type="submit"] {
            background-color: var(--color-accent-orange);
            color: white;
            padding: 12px 20px;
            margin-top: 20px;
            border: none;
            border-radius: 6px;
            cursor: pointer;
            font-size: 16px;
            font-weight: bold;
            transition: background-color 0.3s, transform 0.1s;
            box-shadow: 0 4px 10px rgba(0, 0, 0, 0.2);
        }
        input[type="submit"]:hover {
            background-color: #ff8c3a;
            transform: translateY(-2px);
        }
        input[type="submit"]:active {
            transform: translateY(0);
        }

        /* Link styling for "Start New Session" */
        .results-section a {
            color: var(--color-accent-orange);
            text-decoration: none;
            transition: color 0.3s;
        }
        .results-section a:hover {
            color: #ff8c3a;
            text-decoration: underline;
        }


        /* Error/Feedback Display */
        #feedback-message {
            margin-top: 10px;
            padding: 10px;
            border-radius: 6px;
            background-color: #3e2626;
            color: var(--color-error-red);
            border: 1px solid var(--color-error-red);
            visibility: hidden;
            opacity: 0;
            transition: visibility 0s, opacity 0.5s linear;
        }
        #feedback-message.visible {
            visibility: visible;
            opacity: 1;
        }

        /* Dedicated error message for X field */
        #x-error-message {
            color: var(--color-error-red);
            font-size: 0.9em;
            margin-top: 5px;
            min-height: 1.2em;
        }

        /* Table Styling */
        .results-table {
            width: 100%;
            border-collapse: collapse;
            margin-top: 15px;
            font-size: 0.95em;
        }
        .results-table th, .results-table td {
            border: 1px solid #444;
            padding: 10px;
            text-align: left;
        }
        .results-table th {
            background-color: #3e4451;
            color: var(--color-text-light);
            text-transform: uppercase;
        }
        .results-table td {
            background-color: var(--color-card-bg);
        }
    </style>
</head>
<body>

    <!-- Header -->
    <div class="header">
        <h1>Web Programming Lab 2</h1>
        <p>Student: Стивен Франклин Фейвор Ннаемека | Group: P3230 | Variant: 656565</p>
    </div>

    <div class="main-container">

        <!-- Input Section: Graph and Form -->
        <div class="input-section">
            <h2>Input and Dynamic Area</h2>

            <div id="graph-container">
                <canvas id="graph" width="300" height="300"></canvas>
            </div>

            <!-- Hidden Input for Initial R Value -->
            <c:set var="initialR" value="2"/>
            <c:if test="${not empty sessionScope.results}">
                <c:set var="initialR" value="${sessionScope.results[fn:length(sessionScope.results) - 1].r}"/>
            </c:if>
            <input type="hidden" id="initial-r" value="${initialR}">

            <!-- START OF CORRECTED JSON BLOCK -->
            <c:set var="pointsJsonBuilder" value=""/>
            <c:forEach var="point" items="${sessionScope.results}" varStatus="status">
                <c:set var="hitStatus" value="${point.hit ? 'true' : 'false'}"/>
                <c:set var="pointObject" value="
                    {
                        &quot;x&quot;: ${point.x},
                        &quot;y&quot;: ${point.y},
                        &quot;r&quot;: ${point.r},
                        &quot;hit&quot;: ${hitStatus}
                    }"/>
                <c:set var="pointsJsonBuilder" value="${pointsJsonBuilder}${pointObject}${not status.last ? ',' : ''}"/>
            </c:forEach>
            <input type="hidden"
                   id="initial-points-data"
                   value="[${fn:escapeXml(pointsJsonBuilder)}]">
            <!-- END OF CORRECTED JSON BLOCK -->


            <!-- Input Form -->
            <form id="check-form" action="controller" method="GET">

                <!-- X: Text (-5 ... 5) -->
                <label for="x-input">X Coordinate (-5 to 5):</label>
                <input type="text" id="x-input" name="x" placeholder="Enter number between -5 and 5 (use comma or dot)" required>
                <div id="x-error-message"></div> <!-- Dedicated error message div -->


                <!-- Y: Select (-5 to 3) -->
                <label for="y-select">Y Coordinate:</label>
                <select id="y-select" name="y" required>
                    <option value="" disabled selected>Select Y value</option>
                    <%
                        // Using scriptlet loop to avoid JSTL 'begin < 0' error in WildFly (Jakarta EE 10 compatibility)
                        for (int i = -5; i <= 3; i++) {
                    %>
                            <option value="<%= i %>"><%= i %>
                            </option>
                    <%
                        }
                    %>
                </select>

                <!-- R: Radio (1, 2, 3, 4, 5) -->
                <label>R (Radius):</label>
                <div class="radio-group" id="r-radio-group">
                    <c:forEach var="val" begin="1" end="5">
                        <input type="radio" id="r${val}" name="r" value="${val}" required
                            <c:if test="${val == initialR}">checked</c:if>>
                        <label for="r${val}">${val}</label>
                    </c:forEach>
                </div>

                <input type="submit" value="Check Coordinates">
            </form>

            <div id="feedback-message"></div>
        </div>

        <!-- Results Section: Table of previous checks -->
        <div class="results-section">
            <h2>Previous Checks</h2>
            <c:choose>
                <c:when test="${not empty sessionScope.results}">
                    <table class="results-table">
                        <thead>
                            <tr>
                                <th>X</th>
                                <th>Y</th>
                                <th>R</th>
                                <th>Result</th>
                                <th>Time</th>
                            </tr>
                        </thead>
                        <tbody>
                            <!-- Iterate over the results list stored in the HTTP session -->
                            <c:forEach var="point" items="${sessionScope.results}" varStatus="status">
                                <tr>
                                    <td><fmt:formatNumber value="${point.x}" maxFractionDigits="5"/></td>
                                    <td><fmt:formatNumber value="${point.y}" maxFractionDigits="5"/></td>
                                    <td>${point.r}</td>
                                    <td>${point.result}</td>
                                    <td>${point.currentTime}</td>
                                </tr>
                            </c:forEach>
                        </tbody>
                    </table>
                </c:when>
                <c:otherwise>
                    <p>No previous check results found in the session.</p>
                </c:otherwise>
            </c:choose>

            <!-- THIS LINK IS UPDATED to explicitly signal the Controller to clear the session -->
            <br><a href="controller?action=clear">Start New Session</a>
        </div>
    </div>

    <!-- JavaScript for Client-Side Validation and Canvas Interaction -->
    <script>
        const form = document.getElementById("check-form");
        const xInput = document.getElementById("x-input");
        const xErrorDisplay = document.getElementById("x-error-message");
        const ySelect = document.getElementById("y-select");
        const rRadioGroup = document.getElementById("r-radio-group");
        const feedbackDisplay = document.getElementById("feedback-message");

        const canvas = document.getElementById('graph');
        const ctx = canvas.getContext('2d');
        const canvasWidth = canvas.width;
        const canvasHeight = canvas.height;
        const R_MAX = 5; // The maximum value for R in the coordinate system

        // Global state for R and points history
        let currentR = parseFloat(document.getElementById('initial-r').value) || 2.0;
        let points = [];

        // Colors from CSS variables for graph drawing
        const COLOR_TEXT_LIGHT = getComputedStyle(document.documentElement).getPropertyValue('--color-text-light').trim();
        const COLOR_ACCENT_BLUE_AREA = getComputedStyle(document.documentElement).getPropertyValue('--color-accent-blue-area').trim();
        const COLOR_ACCENT_BLUE_BORDER = '#4d80a8'; // Slightly lighter blue for border
        const COLOR_CANVAS_BG = '#3e4451'; // From CSS


        // --- Utility Functions (Graphics helpers for Canvas) ---

        /**
         * Converts Cartesian coordinate (x, y) to Canvas pixel coordinate (px, py).
         * @param {number} x - Cartesian X coordinate.
         * @param {number} y - Cartesian Y coordinate.
         */
        function toPixel(x, y) {
            const scale = canvasWidth / (2 * R_MAX);
            const centerX = canvasWidth / 2;
            const centerY = canvasHeight / 2;

            const px = centerX + x * scale;
            const py = centerY - y * scale;

            return { px, py };
        }

        /**
         * Converts Canvas pixel coordinate (px, py) to Cartesian coordinate (x, y).
         */
        function toCartesian(px, py) {
            const scale = canvasWidth / (2 * R_MAX);
            const centerX = canvasWidth / 2;
            const centerY = canvasHeight / 2;

            const x = (px - centerX) / scale;
            const y = (centerY - py) / scale;

            return { x, y };
        }

        /**
         * Draws a single historical point on the canvas.
         */
         function drawPoint(x, y, r, hit) {
            const { px, py } = toPixel(x, y);

            ctx.beginPath();
            ctx.arc(px, py, 4, 0, Math.PI * 2);
            ctx.fillStyle = hit ? 'lime' : 'red';
            ctx.fill();
            ctx.closePath();

            ctx.strokeStyle = hit ? 'darkgreen' : 'darkred';
            ctx.lineWidth = 1;
            ctx.stroke();
        }

        /**
         * Draws the graph axes and the dynamically scaled area with the CORRECT Lab 2 geometry.
         * Geometry:
         * 1. Q1: Rectangle (0 <= x <= R, 0 <= y <= R/2)
         * 2. Q2: Triangle (Vertices: (0, 0), (0, R), (-R/2, 0))
         * 3. Q3: Quarter Circle (Center: (0, 0), Radius: R/2)
         */
        function drawGraph(rValue) {
            ctx.clearRect(0, 0, canvasWidth, canvasHeight);

            const scale = canvasWidth / (2 * R_MAX);
            const centerX = canvasWidth / 2;
            const centerY = canvasHeight / 2;

            const rPx = rValue * scale;
            const rHalfPx = rValue / 2 * scale;

            // Region style - Use the dark blue accent color
            ctx.fillStyle = COLOR_ACCENT_BLUE_AREA;
            ctx.strokeStyle = COLOR_ACCENT_BLUE_BORDER;
            ctx.lineWidth = 1;

            // --- Draw the Composite Shape in three distinct parts ---

            // 1. Q1 Rectangle (0, 0) to (R, R/2)
            ctx.beginPath();
            ctx.rect(centerX, centerY - rHalfPx, rPx, rHalfPx);
            ctx.fill(); ctx.stroke();

            // 2. Q2 Triangle (Vertices: (0, 0), (0, R), (-R/2, 0))
            ctx.beginPath();
            ctx.moveTo(centerX, centerY); // (0, 0)
            ctx.lineTo(centerX, centerY - rPx); // (0, R)
            ctx.lineTo(centerX - rHalfPx, centerY); // (-R/2, 0)
            ctx.closePath();
            ctx.fill(); ctx.stroke();

            // 3. Q3 Quarter Circle (Center: (0, 0), Radius: R/2)
            ctx.beginPath();
            ctx.moveTo(centerX, centerY); // Start at (0, 0)
            ctx.lineTo(centerX, centerY + rHalfPx); // Line from (0, 0) to (0, -R/2)

            // Arc from (0, -R/2) to (-R/2, 0)
            ctx.arc(
                centerX,
                centerY,
                rHalfPx,
                Math.PI / 2,
                Math.PI,
                false
            );

            ctx.closePath();
            ctx.fill(); ctx.stroke();


            // --- Axes and Labels ---
            ctx.strokeStyle = COLOR_TEXT_LIGHT; // White/light color for axis lines
            ctx.fillStyle = COLOR_TEXT_LIGHT;
            ctx.lineWidth = 1;
            ctx.font = "12px Arial";

            // Draw X and Y Axes
            ctx.beginPath();
            ctx.moveTo(0, centerY); ctx.lineTo(canvasWidth, centerY); // X-axis
            ctx.moveTo(centerX, 0); ctx.lineTo(centerX, canvasHeight); // Y-axis
            ctx.stroke();

            // Axis labels and tick marks
            const tickLength = 5;
            const rTickValues = [-rValue, -rValue / 2, rValue / 2, rValue];

            rTickValues.forEach(val => {
                // X-axis ticks
                const xCoord = toPixel(val, 0);
                ctx.beginPath();
                ctx.moveTo(xCoord.px, centerY - tickLength);
                ctx.lineTo(xCoord.px, centerY + tickLength);
                ctx.stroke();
                ctx.fillText(val.toFixed(val % 1 === 0 ? 0 : 1), xCoord.px - 5, centerY + 20);

                // Y-axis ticks
                const yCoord = toPixel(0, val);
                ctx.beginPath();
                ctx.moveTo(centerX - tickLength, yCoord.py);
                ctx.lineTo(centerX + tickLength, yCoord.py);
                ctx.stroke();
                if (val !== 0) {
                    ctx.fillText(val.toFixed(val % 1 === 0 ? 0 : 1), centerX + 10, yCoord.py + 5);
                }
            });

            // Draw axis end labels (X and Y) and the center '0'
            ctx.fillText("X", canvasWidth - 15, centerY + 15);
            ctx.fillText("Y", centerX + 10, 15);
            ctx.fillText("0", centerX + 5, centerY - 5);

            // X-axis arrow
            ctx.beginPath();
            ctx.moveTo(canvasWidth - 5, centerY - 3); ctx.lineTo(canvasWidth, centerY); ctx.lineTo(canvasWidth - 5, centerY + 3);
            ctx.stroke();
            // Y-axis arrow
            ctx.beginPath();
            ctx.moveTo(centerX - 3, 5); ctx.lineTo(centerX, 0); ctx.lineTo(centerX + 3, 5);
            ctx.stroke();
        }


        // --- State Initialization and Drawing ---

        // 1. Load historical points from the hidden JSTL input
        function loadInitialPoints() {
            const dataElement = document.getElementById('initial-points-data');
            const jsonText = dataElement.value.replace(/&quot;/g, '"').trim();

            try {
                if (jsonText.length > 2) {
                    const parsedJsonText = jsonText.startsWith('[') && jsonText.endsWith(']')
                                           ? jsonText : '[' + jsonText + ']';

                    const parsedPoints = JSON.parse(parsedJsonText);
                    points = parsedPoints.map(p => ({
                        x: p.x,
                        y: p.y,
                        r: p.r,
                        hit: p.hit === true || p.hit === 'true'
                    }));
                }
            } catch (e) {
                console.error("Error parsing initial points data. Raw data:", jsonText, "Error:", e);
                points = [];
            }
        }

        // 2. Draw the initial graph and points
        loadInitialPoints();
        drawGraph(currentR);
        points.forEach(p => drawPoint(p.x, p.y, p.r || currentR, p.hit));


        // --- Validation and Event Handlers ---

        function displayGlobalFeedback(message) {
            feedbackDisplay.textContent = message;
            feedbackDisplay.classList.add("visible");
            // Hide after 3 seconds
            setTimeout(() => {
                feedbackDisplay.classList.remove("visible");
            }, 3000);
        }

        /**
         * Displays the dedicated error message for the X field.
         */
        function displayXError(message) {
            xErrorDisplay.textContent = message;
        }


        /**
         * Performs strict validation on the X input value, allowing comma or dot as decimal separator.
         * @param {string} rawValue - The raw input string from the X field.
         * @returns {string | null} An error message string if invalid, or null if valid.
         */
        function validateXInput(rawValue) {
            const trimmedVal = rawValue.trim();

            if (trimmedVal === "") {
                return "X coordinate is required.";
            }

            // --- 1. Separator and Formatting Check ---
            // Check for multiple separators (e.g., '4,3,1' or '4.3.1')
            if ((trimmedVal.match(/[.,]/g) || []).length > 1) {
                return "Only one decimal separator (comma or dot) is allowed.";
            }

            // Normalize: Replace comma with dot for standard numeric parsing.
            const normalizedVal = trimmedVal.replace(',', '.');

            // Check if only a separator or sign was entered (e.g., '.', ',', '-')
            if (normalizedVal === '.' || normalizedVal === '-') {
                 return "Invalid format. Must be a number (e.g., 4,3 or -1).";
            }

            // --- 2. Strict format check using regex (on the normalized dot-separated value) ---
            // Pattern: Optional negative sign, one or more digits, optional decimal part (. followed by one or more digits).
            if (!/^-?\d+(\.\d+)?$/.test(normalizedVal)) {
                return "Invalid format. Must be a number (e.g., 4,3 or -1).";
            }

            // --- 3. Check for excessive decimal places ---
            const parts = normalizedVal.split('.');
            if (parts.length > 1 && parts[1].length > 15) {
                return "Too many decimal places (max 15 allowed).";
            }

            // --- 4. Range check ---
            const xVal = parseFloat(normalizedVal);

            if (isNaN(xVal) || xVal < -5 || xVal > 5) {
                return "Value must be within the range [-5; 5].";
            }

            // Success: Return null
            return null;
        }

        // Real-time validation for the X input field
        xInput.addEventListener('input', function() {
            const error = validateXInput(this.value);
            displayXError(error || ""); // Display error or clear the message
        });

        // Handle R change to redraw the area instantly
        rRadioGroup.addEventListener('change', function(e) {
            currentR = parseFloat(e.target.value);
            drawGraph(currentR);
            // Redraw points using their recorded R, or the current R if not recorded
            points.forEach(p => drawPoint(p.x, p.y, p.r || currentR, p.hit));
        });

        // 1. Client-Side Form Validation on Submit
        form.addEventListener('submit', function(e) {

            const xError = validateXInput(xInput.value);
            displayXError(xError || "");

            if (xError) {
                e.preventDefault(); // Stop form submission if X is invalid
                displayGlobalFeedback("Please fix the X input error before submitting.");
                return;
            }

            const rChecked = document.querySelector('input[name="r"]:checked');

            if (!rChecked) {
                e.preventDefault();
                displayGlobalFeedback("Validation Error: Please select an R value.");
                return;
            }

            // CRITICAL STEP: Normalize the X value to DOT separator right before submission.
            xInput.value = xInput.value.trim().replace(',', '.');

            // If validation passes, proceed with form submission (this.submit() will run automatically)
        });

        // 2. Graph Click Interaction
        canvas.addEventListener('click', function(e) {
            const rChecked = document.querySelector('input[name="r"]:checked');

            if (!rChecked) {
                displayGlobalFeedback("R is not established. Please choose an R value before clicking the graph.");
                return;
            }

            const rValue = parseFloat(rChecked.value);

            // Get click coordinates relative to the canvas
            const rect = canvas.getBoundingClientRect();
            const clickX = e.clientX - rect.left;
            const clickY = e.clientY - rect.top;

            // Convert pixel coordinates to Cartesian (X, Y) coordinates
            const { x: xCoordinate, y: yCoordinate } = toCartesian(clickX, clickY);

            // Clamp X coordinates to the required server range for stability
            const clampedX = Math.min(5, Math.max(-5, xCoordinate));

            // Prepare for submission (sends data via GET to ControllerServlet)
            const submitForm = document.createElement('form');
            submitForm.method = 'GET';
            submitForm.action = 'controller';

            function appendHiddenInput(name, value) {
                const input = document.createElement('input');
                input.type = 'hidden';
                input.name = name;
                // Round to 5 decimal places for consistency
                input.value = typeof value === 'number' ? value.toFixed(5) : value;
                submitForm.appendChild(input);
            }

            // Note: Since the values come from the canvas (parseFloat), they are already dot-separated.
            appendHiddenInput('x', clampedX);
            appendHiddenInput('y', yCoordinate);
            appendHiddenInput('r', rValue);

            document.body.appendChild(submitForm);
            submitForm.submit();
        });

    </script>

</body>
</html>
