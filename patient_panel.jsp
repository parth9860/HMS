<%@ page import="java.sql.*, utils.DBConnection" %>
<%
    // Ensure the patient is logged in
    String role = (String) session.getAttribute("role");
    String username = (String) session.getAttribute("user");
    if (role == null || !"PATIENT".equals(role)) {
        response.sendRedirect("index.html");
        return;
    }
    
    // Fetch patient info
    int patId = 0;
    String patName = "", patDob = "", patGender = "", patEmail = "", patPhone = "", patBlood = "", patAddress = "";
    Connection connPat = null;
    PreparedStatement pstP = null;
    ResultSet rsP = null;
    try {
        connPat = DBConnection.getConnection();
        pstP = connPat.prepareStatement("SELECT * FROM patient WHERE username=?");
        pstP.setString(1, username);
        rsP = pstP.executeQuery();
        if(rsP.next()) {
            patId = rsP.getInt("patient_id");
            patName = rsP.getString("full_name");
            patDob = rsP.getString("dob") != null ? rsP.getString("dob") : "";
            patGender = rsP.getString("gender") != null ? rsP.getString("gender") : "";
            patEmail = rsP.getString("email") != null ? rsP.getString("email") : "";
            patPhone = rsP.getString("phone") != null ? rsP.getString("phone") : "";
            patBlood = rsP.getString("blood_group") != null ? rsP.getString("blood_group") : "";
            patAddress = rsP.getString("address") != null ? rsP.getString("address") : "";
        }
    } catch(Exception e) { e.printStackTrace(); } 
    finally { if(rsP!=null)rsP.close(); if(pstP!=null)pstP.close(); }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>HMS | Patient Portal</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="css/style.css">
    <style>
        .panel-section { display: none; animation: fadeIn 0.4s ease-out; }
        .panel-section.active { display: block; }
        .hero-banner { width: 100%; height: 250px; object-fit: cover; border-radius: var(--border-radius); box-shadow: var(--shadow-soft); margin-bottom: 25px; }
        .profile-grid { display: grid; grid-template-columns: 1fr 2fr; gap: 30px; }
        .profile-card { background: white; border-radius: 15px; padding: 30px; box-shadow: var(--shadow-soft); text-align: center; }
        .profile-avatar { width: 120px; height: 120px; border-radius: 50%; border: 4px solid var(--primary-light); margin: 0 auto 15px; object-fit: cover; }
        .info-form { background: white; border-radius: 15px; padding: 30px; box-shadow: var(--shadow-soft); }
        .form-row { display: grid; grid-template-columns: 1fr 1fr; gap: 20px; margin-bottom: 15px;}
    </style>
</head>
<body>
    <div class="app-container">
        <!-- Sidebar -->
        <aside class="sidebar">
            <div class="sidebar-header">
                <div class="sidebar-logo">
                    <i class="fas fa-hospital-user"></i> MediCore
                </div>
            </div>
            <ul class="sidebar-menu" style="overflow-y: auto;">
                <li class="menu-item"><a href="#" class="menu-link active" onclick="switchTab(event, 'dashboard-view')"><i class="fas fa-chart-pie"></i> Dashboard Overview</a></li>
                <li class="menu-item"><a href="#" class="menu-link" onclick="switchTab(event, 'profile-view')"><i class="fas fa-user"></i> Profile Management</a></li>
                <li class="menu-item"><a href="#" class="menu-link" onclick="switchTab(event, 'book-view')"><i class="fas fa-calendar-plus"></i> Book Appointment</a></li>
                <li class="menu-item"><a href="#" class="menu-link" onclick="switchTab(event, 'records-view')"><i class="fas fa-notes-medical"></i> Medical Records</a></li>
                <li class="menu-item" style="border-top: 1px solid var(--border); margin-top: 10px; padding-top: 10px;">
                    <a href="index.html" class="menu-link text-danger"><i class="fas fa-sign-out-alt"></i> Logout</a>
                </li>
            </ul>
        </aside>

        <!-- Main Content -->
        <main class="main-content">
            <header class="top-header">
                <div class="header-left">
                    <h2 style="margin:0; font-size: 1.4rem;">Hello, <%= patName %> <span class="badge badge-success" style="font-size:0.8rem; margin-left:10px;">Patient Portal</span></h2>
                </div>
            </header>

            <div class="content-body" style="overflow-y: auto;">
                
                <!-- DASHBOARD TAB -->
                <div id="dashboard-view" class="panel-section active">
                    <% 
                        int patTotalApt = 0;
                        double unpaidBills = 0.0;
                        double paidBills = 0.0;
                        
                        PreparedStatement pstS1 = null;
                        PreparedStatement pstS2 = null;
                        PreparedStatement pstS3 = null;
                        ResultSet rS1 = null;
                        ResultSet rS2 = null;
                        ResultSet rS3 = null;
                        try {
                            pstS1 = connPat.prepareStatement("SELECT count(*) FROM appointment WHERE patient_id=?");
                            pstS1.setInt(1, patId);
                            rS1 = pstS1.executeQuery();
                            if(rS1.next()) patTotalApt = rS1.getInt(1);
                            
                            pstS2 = connPat.prepareStatement("SELECT COALESCE(SUM(total_amount),0) FROM bill WHERE patient_id=? AND payment_status='UNPAID'");
                            pstS2.setInt(1, patId);
                            rS2 = pstS2.executeQuery();
                            if(rS2.next()) unpaidBills = rS2.getDouble(1);
                            
                            pstS3 = connPat.prepareStatement("SELECT COALESCE(SUM(total_amount),0) FROM bill WHERE patient_id=? AND payment_status='PAID'");
                            pstS3.setInt(1, patId);
                            rS3 = pstS3.executeQuery();
                            if(rS3.next()) paidBills = rS3.getDouble(1);
                        } catch(Exception e) { e.printStackTrace(); } 
                        finally {
                            if(rS1!=null)rS1.close(); if(pstS1!=null)pstS1.close();
                            if(rS2!=null)rS2.close(); if(pstS2!=null)pstS2.close();
                            if(rS3!=null)rS3.close(); if(pstS3!=null)pstS3.close();
                        }
                    %>

                    <img src="img/patient_banner_1774160529840.png" alt="Patient Dashboard" class="hero-banner">

                    <!-- KPI Cards -->
                    <div style="display: grid; grid-template-columns: repeat(3, 1fr); gap: 20px; margin-bottom: 30px;">
                        <div class="glass-panel" style="display:flex; align-items:center; gap:20px; padding:20px;">
                            <div style="width:50px; height:50px; border-radius:10px; background:rgba(30, 58, 138, 0.1); color:#1e3a8a; display:flex; align-items:center; justify-content:center; font-size:1.5rem;">
                                <i class="fas fa-calendar-check"></i>
                            </div>
                            <div>
                                <h3 style="margin:0; font-size:1.8rem; font-weight:700;"><%= patTotalApt %></h3>
                                <p style="margin:0; color:var(--text-muted); font-size:0.9rem;">Total Appointments</p>
                            </div>
                        </div>
                        
                        <div class="glass-panel" style="display:flex; align-items:center; gap:20px; padding:20px;">
                            <div style="width:50px; height:50px; border-radius:10px; background:rgba(239, 68, 68, 0.1); color:#ef4444; display:flex; align-items:center; justify-content:center; font-size:1.5rem;">
                                <i class="fas fa-file-invoice-dollar"></i>
                            </div>
                            <div>
                                <h3 style="margin:0; font-size:1.8rem; font-weight:700;">$<%= (int)unpaidBills %></h3>
                                <p style="margin:0; color:var(--text-muted); font-size:0.9rem;">Unpaid Balance</p>
                            </div>
                        </div>
                        
                        <div class="glass-panel" style="display:flex; align-items:center; gap:20px; padding:20px;">
                            <div style="width:50px; height:50px; border-radius:10px; background:rgba(16, 185, 129, 0.1); color:#10b981; display:flex; align-items:center; justify-content:center; font-size:1.5rem;">
                                <i class="fas fa-check-circle"></i>
                            </div>
                            <div>
                                <h3 style="margin:0; font-size:1.8rem; font-weight:700;">$<%= (int)paidBills %></h3>
                                <p style="margin:0; color:var(--text-muted); font-size:0.9rem;">Total Paid</p>
                            </div>
                        </div>
                    </div>

                    <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 20px;">
                        <!-- Appointments -->
                        <div class="glass-panel animate-slide-up" style="animation-delay: 0.1s;">
                            <h3 style="margin-top:0; color:var(--primary); border-bottom:1px solid var(--border); padding-bottom:10px;"><i class="fas fa-calendar-check"></i> Recent Appointments</h3>
                            
                            <table class="modern-table" style="margin-top: 15px;">
                                <thead>
                                    <tr>
                                        <th>Date</th>
                                        <th>Doctor</th>
                                        <th>Status</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <%
                                        PreparedStatement pstA = null;
                                        ResultSet rsA = null;
                                        try {
                                            String sql = "SELECT a.appointment_date, a.appointment_time, a.status, d.full_name, d.specialization " +
                                                         "FROM appointment a JOIN doctor d ON a.doctor_id = d.doctor_id " +
                                                         "WHERE a.patient_id = ? ORDER BY a.appointment_date DESC LIMIT 5";
                                            pstA = connPat.prepareStatement(sql);
                                            pstA.setInt(1, patId);
                                            rsA = pstA.executeQuery();
                                            
                                            while(rsA.next()) {
                                                String stat = rsA.getString("status");
                                                String badge = "COMPLETED".equals(stat) ? "badge-success" : ("PENDING".equals(stat) ? "badge-warning" : "badge-primary");
                                    %>
                                    <tr>
                                        <td><%= rsA.getString("appointment_date") %>  <span style="font-size:0.8rem;color:var(--text-muted);"><%= rsA.getString("appointment_time") %></span></td>
                                        <td>Dr. <%= rsA.getString("full_name") %><br><span style="font-size:0.8rem;color:var(--text-muted);"><%= rsA.getString("specialization") %></span></td>
                                        <td><span class="badge <%= badge %>"><%= stat %></span></td>
                                    </tr>
                                    <%
                                            }
                                        } catch(Exception e) { e.printStackTrace(); } 
                                        finally { if(rsA!=null) rsA.close(); if(pstA!=null) pstA.close(); }
                                    %>
                                </tbody>
                            </table>
                            <button class="btn btn-outline" style="width:100%; margin-top:15px;" onclick="switchTab(event, 'book-view')">Book New Appointment</button>
                        </div>

                        <!-- Billing -->
                        <div class="glass-panel animate-slide-up" style="animation-delay: 0.2s;">
                            <h3 style="margin-top:0; color:var(--primary); border-bottom:1px solid var(--border); padding-bottom:10px;"><i class="fas fa-file-invoice-dollar"></i> My Bills</h3>
                            
                            <table class="modern-table" style="margin-top: 15px;">
                                <thead>
                                    <tr>
                                        <th>ID</th>
                                        <th>Amount</th>
                                        <th>Status</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <%
                                        PreparedStatement pstB = null;
                                        ResultSet rsB = null;
                                        try {
                                            String sql = "SELECT bill_id, total_amount, payment_status FROM bill WHERE patient_id = ? ORDER BY bill_date DESC LIMIT 5";
                                            pstB = connPat.prepareStatement(sql);
                                            pstB.setInt(1, patId);
                                            rsB = pstB.executeQuery();
                                            
                                            while(rsB.next()) {
                                                String stat = rsB.getString("payment_status");
                                                String badge = "PAID".equalsIgnoreCase(stat) ? "badge-success" : "badge-warning";
                                    %>
                                    <tr>
                                        <td>#INV-<%= String.format("%03d", rsB.getInt("bill_id")) %></td>
                                        <td>$<%= rsB.getDouble("total_amount") %></td>
                                        <td><span class="badge <%= badge %>"><%= stat %></span></td>
                                    </tr>
                                    <%
                                            }
                                        } catch(Exception e) { e.printStackTrace(); } 
                                        finally { 
                                            if(rsB!=null) rsB.close(); 
                                            if(pstB!=null) pstB.close();
                                        }
                                    %>
                                </tbody>
                            </table>
                        </div>
                    </div>
                </div>

                <!-- PROFILE TAB -->
                <div id="profile-view" class="panel-section">
                    <div class="profile-grid">
                        <div class="profile-card">
                            <img src="https://ui-avatars.com/api/?name=<%= java.net.URLEncoder.encode(patName) %>&background=e0e7ff&color=4f46e5&size=120" alt="Avatar" class="profile-avatar">
                            <h3 style="margin:10px 0 5px;"><%= patName %></h3>
                            <p style="color:var(--text-muted); margin:0;">Patient ID: #PAT-<%= String.format("%04d", patId) %></p>
                            <span class="badge badge-primary" style="margin-top:10px; display:inline-block;">Status: Active</span>
                        </div>
                        
                        <div class="info-form">
                            <h3 style="margin-top:0; color:var(--primary); border-bottom:1px solid var(--border); padding-bottom:10px; margin-bottom:20px;">
                                <i class="fas fa-user-edit"></i> Personal Information
                            </h3>
                            <!-- Post back to PatientServlet, similar logic -->
                            <form action="patientController" method="POST">
                                <input type="hidden" name="action" value="update_profile">
                                <input type="hidden" name="patient_id" value="<%= patId %>">
                                
                                <div class="form-row">
                                    <div class="form-group">
                                        <label class="form-label">Full Name</label>
                                        <input type="text" class="form-control" name="full_name" value="<%= patName %>" required readonly>
                                        <small style="color:var(--text-muted);">Name changes require admin approval.</small>
                                    </div>
                                    <div class="form-group">
                                        <label class="form-label">Date of Birth</label>
                                        <input type="date" class="form-control" name="dob" value="<%= patDob %>">
                                    </div>
                                </div>
                                <div class="form-row">
                                    <div class="form-group">
                                        <label class="form-label">Email Address</label>
                                        <input type="email" class="form-control" name="email" value="<%= patEmail %>" required>
                                    </div>
                                    <div class="form-group">
                                        <label class="form-label">Phone Number</label>
                                        <input type="text" class="form-control" name="phone" value="<%= patPhone %>">
                                    </div>
                                </div>
                                <div class="form-row">
                                    <div class="form-group">
                                        <label class="form-label">Gender</label>
                                        <select class="form-control" name="gender">
                                            <option value="Male" <%= "Male".equals(patGender)?"selected":"" %>>Male</option>
                                            <option value="Female" <%= "Female".equals(patGender)?"selected":"" %>>Female</option>
                                            <option value="Other" <%= "Other".equals(patGender)?"selected":"" %>>Other</option>
                                        </select>
                                    </div>
                                    <div class="form-group">
                                        <label class="form-label">Blood Group</label>
                                        <select class="form-control" name="blood_group">
                                            <option value="">Unknown</option>
                                            <option value="A+" <%= "A+".equals(patBlood)?"selected":"" %>>A+</option>
                                            <option value="A-" <%= "A-".equals(patBlood)?"selected":"" %>>A-</option>
                                            <option value="B+" <%= "B+".equals(patBlood)?"selected":"" %>>B+</option>
                                            <option value="B-" <%= "B-".equals(patBlood)?"selected":"" %>>B-</option>
                                            <option value="O+" <%= "O+".equals(patBlood)?"selected":"" %>>O+</option>
                                            <option value="O-" <%= "O-".equals(patBlood)?"selected":"" %>>O-</option>
                                            <option value="AB+" <%= "AB+".equals(patBlood)?"selected":"" %>>AB+</option>
                                            <option value="AB-" <%= "AB-".equals(patBlood)?"selected":"" %>>AB-</option>
                                        </select>
                                    </div>
                                </div>
                                <div class="form-group">
                                    <label class="form-label">Residential Address</label>
                                    <textarea class="form-control" rows="3" name="address"><%= patAddress %></textarea>
                                </div>
                                <button type="submit" class="btn btn-primary" style="width:100%; margin-top:10px;">Save Profile Updates</button>
                            </form>
                        </div>
                    </div>
                </div>

                <!-- BOOK APPOINTMENT TAB -->
                <div id="book-view" class="panel-section">
                    <div class="info-form" style="max-width: 800px; margin: 0 auto;">
                        <h3 style="margin-top:0; color:var(--primary); border-bottom:1px solid var(--border); padding-bottom:10px; margin-bottom:20px; text-align:center;">
                            <i class="fas fa-calendar-plus"></i> Request New Appointment
                        </h3>
                        
                        <form action="appointmentController" method="POST">
                            <input type="hidden" name="action" value="book_patient">
                            <input type="hidden" name="patient_id" value="<%= patId %>">
                            
                            <div class="form-group">
                                <label class="form-label">Select Specialist Doctor</label>
                                <select class="form-control" name="doctor_id" required>
                                    <option value="">-- Choose Doctor --</option>
                                    <%
                                        PreparedStatement pstDoc = null;
                                        ResultSet rsDoc = null;
                                        try {
                                            pstDoc = connPat.prepareStatement("SELECT doctor_id, full_name, specialization FROM doctor ORDER BY full_name");
                                            rsDoc = pstDoc.executeQuery();
                                            while(rsDoc.next()) {
                                    %>
                                    <option value="<%= rsDoc.getInt("doctor_id") %>">Dr. <%= rsDoc.getString("full_name") %> (<%= rsDoc.getString("specialization") %>)</option>
                                    <%      } 
                                        } catch(Exception e) { } 
                                        finally { if(rsDoc!=null)rsDoc.close(); if(pstDoc!=null)pstDoc.close(); }
                                    %>
                                </select>
                            </div>
                            
                            <div class="form-row">
                                <div class="form-group">
                                    <label class="form-label">Preferred Date</label>
                                    <input type="date" class="form-control" name="appointment_date" id="patBookingDate" required>
                                </div>
                                <div class="form-group">
                                    <label class="form-label">Preferred Time</label>
                                    <select class="form-control" name="appointment_time" required>
                                        <option value="">-- Select Slot --</option>
                                        <option value="09:00:00">09:00 AM - 10:00 AM</option>
                                        <option value="10:00:00">10:00 AM - 11:00 AM</option>
                                        <option value="11:30:00">11:30 AM - 12:30 PM</option>
                                        <option value="14:00:00">02:00 PM - 03:00 PM</option>
                                        <option value="15:30:00">03:30 PM - 04:30 PM</option>
                                    </select>
                                </div>
                            </div>
                            
                            <div class="form-group" style="margin-top:15px;">
                                <label class="form-label">Symptoms / Reason for visit</label>
                                <textarea name="symptoms" class="form-control" rows="4" placeholder="Please describe your symptoms briefly..."></textarea>
                            </div>
                            
                            <button type="submit" class="btn btn-primary" style="width: 100%; padding:15px; font-size:1.1rem; margin-top:20px;">
                                Submit Appointment Request <i class="fas fa-paper-plane" style="margin-left:5px;"></i>
                            </button>
                        </form>
                    </div>
                </div>

                <!-- RECORDS TAB -->
                <div id="records-view" class="panel-section">
                    <div class="glass-panel text-center" style="padding: 60px 20px;">
                        <i class="fas fa-file-medical-alt" style="font-size: 4rem; color: var(--primary); opacity: 0.5; margin-bottom: 20px;"></i>
                        <h2 style="margin-top: 0;">Digital Medical Records</h2>
                        <p style="color: var(--text-muted); max-width: 500px; margin: 0 auto 20px;">
                            Your lab reports, prescriptions, and detailed medical history will appear here once uploaded by your doctor.
                        </p>
                        <button class="btn btn-outline" disabled>No Records Available Yet</button>
                    </div>
                </div>

            </div>
        </main>
    </div>

    <% if(connPat != null) { try { connPat.close(); } catch(Exception e){} } %>

    <script src="js/app.js"></script>
    <script>
        function switchTab(e, tabId) {
            e.preventDefault();
            
            // Remove active from all links
            document.querySelectorAll('.sidebar-menu .menu-link').forEach(link => {
                link.classList.remove('active');
            });
            
            // Add active to clicked log
            e.currentTarget.classList.add('active');
            
            // Hide all sections
            document.querySelectorAll('.panel-section').forEach(sec => {
                sec.classList.remove('active');
            });
            
            // Show target section
            document.getElementById(tabId).classList.add('active');
        }

        // Set min date for booking
        if(document.getElementById('patBookingDate')) {
            const today = new Date().toISOString().split('T')[0];
            document.getElementById('patBookingDate').setAttribute('min', today);
        }
    </script>
</body>
</html>
