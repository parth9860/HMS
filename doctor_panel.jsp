<%@ page import="java.sql.*, utils.DBConnection" %>
<%
    String role = (String) session.getAttribute("role");
    String username = (String) session.getAttribute("user");
    if (role == null || !"DOCTOR".equals(role)) {
        response.sendRedirect("index.html");
        return;
    }

    int docId = 0;
    String docName = "", docSpec = "", docEmail = "", docPhone = "", docAvail = "";
    double docFee = 0;
    Connection conn = null;
    PreparedStatement pst = null;
    ResultSet rs = null;
    try {
        conn = DBConnection.getConnection();
        pst = conn.prepareStatement("SELECT * FROM doctor WHERE username=?");
        pst.setString(1, username);
        rs = pst.executeQuery();
        if (rs.next()) {
            docId       = rs.getInt("doctor_id");
            docName     = rs.getString("full_name");
            docSpec     = rs.getString("specialization");
            docEmail    = rs.getString("email");
            docPhone    = rs.getString("phone");
            docAvail    = rs.getString("availability");
            docFee      = rs.getDouble("consultation_fee");
        }
    } catch(Exception e) { e.printStackTrace(); }
    finally { if(rs!=null)rs.close(); if(pst!=null)pst.close(); }

    int totalApt = 0, pendingApt = 0, completedApt = 0, totalPat = 0;
    try {
        PreparedStatement s1 = conn.prepareStatement("SELECT count(*) FROM appointment WHERE doctor_id=?");
        s1.setInt(1, docId); rs = s1.executeQuery(); if(rs.next()) totalApt = rs.getInt(1); rs.close(); s1.close();

        PreparedStatement s2 = conn.prepareStatement("SELECT count(*) FROM appointment WHERE doctor_id=? AND status='PENDING'");
        s2.setInt(1, docId); rs = s2.executeQuery(); if(rs.next()) pendingApt = rs.getInt(1); rs.close(); s2.close();

        PreparedStatement s3 = conn.prepareStatement("SELECT count(*) FROM appointment WHERE doctor_id=? AND status='COMPLETED'");
        s3.setInt(1, docId); rs = s3.executeQuery(); if(rs.next()) completedApt = rs.getInt(1); rs.close(); s3.close();

        PreparedStatement s4 = conn.prepareStatement("SELECT count(DISTINCT patient_id) FROM appointment WHERE doctor_id=?");
        s4.setInt(1, docId); rs = s4.executeQuery(); if(rs.next()) totalPat = rs.getInt(1); rs.close(); s4.close();
    } catch(Exception e) { e.printStackTrace(); }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>HMS | Dr. <%= docName %></title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="css/style.css">
    <style>
        /* ── Tab SPA System ── */
        .tab-content { display: none; animation: fadeIn 0.4s ease; }
        .tab-content.active { display: block; }

        /* ── KPI Strip ── */
        .kpi-grid { display: grid; grid-template-columns: repeat(4, 1fr); gap: 18px; margin-bottom: 28px; }
        .kpi-card {
            background: white;
            border-radius: 16px;
            padding: 22px 20px;
            display: flex;
            align-items: center;
            gap: 18px;
            box-shadow: 0 4px 20px rgba(0,0,0,0.06);
            border: 1px solid rgba(0,0,0,0.04);
            transition: transform 0.2s, box-shadow 0.2s;
        }
        .kpi-card:hover { transform: translateY(-4px); box-shadow: 0 12px 30px rgba(0,0,0,0.1); }
        .kpi-icon { width: 52px; height: 52px; border-radius: 14px; display: flex; align-items: center; justify-content: center; font-size: 1.4rem; flex-shrink: 0; }
        .kpi-card h3 { margin: 0; font-size: 2rem; font-weight: 700; color: var(--text-main); }
        .kpi-card p { margin: 2px 0 0; font-size: 0.82rem; color: var(--text-muted); font-weight: 500; }

        /* ── Appointment Cards ── */
        .apt-card {
            background: white;
            border-radius: 14px;
            padding: 18px 22px;
            margin-bottom: 14px;
            display: flex;
            align-items: center;
            gap: 18px;
            box-shadow: 0 3px 12px rgba(0,0,0,0.06);
            border-left: 4px solid var(--primary);
            transition: transform 0.2s;
        }
        .apt-card:hover { transform: translateX(4px); }
        .apt-card.status-COMPLETED { border-left-color: #10b981; }
        .apt-card.status-PENDING   { border-left-color: #f59e0b; }
        .apt-card.status-CANCELLED { border-left-color: #ef4444; }
        .apt-card.status-CONFIRMED { border-left-color: #3b82f6; }
        .apt-avatar { width: 48px; height: 48px; border-radius: 50%; object-fit: cover; }
        .apt-info { flex: 1; }
        .apt-info h4 { margin: 0 0 4px; font-size: 1rem; color: var(--text-main); }
        .apt-info p  { margin: 0; font-size: 0.82rem; color: var(--text-muted); }
        .apt-time { text-align: right; }
        .apt-time .time-big { font-size: 1.1rem; font-weight: 700; color: var(--primary); }
        .apt-time .date-sm  { font-size: 0.78rem; color: var(--text-muted); margin-top: 2px; }

        /* ── Status badge overrides ── */
        .status-chip {
            display: inline-block;
            padding: 3px 10px;
            border-radius: 20px;
            font-size: 0.75rem;
            font-weight: 600;
        }
        .chip-PENDING   { background: rgba(245,158,11,0.1); color: #d97706; }
        .chip-COMPLETED { background: rgba(16,185,129,0.1); color: #059669; }
        .chip-CONFIRMED { background: rgba(59,130,246,0.1); color: #2563eb; }
        .chip-CANCELLED { background: rgba(239,68,68,0.1);  color: #dc2626; }

        /* ── Profile Card ── */
        .profile-hero {
            background: linear-gradient(135deg, #1e40af, #0ea5e9);
            border-radius: 20px;
            padding: 35px;
            color: white;
            display: flex;
            align-items: center;
            gap: 30px;
            margin-bottom: 25px;
        }
        .profile-hero img { width: 90px; height: 90px; border-radius: 50%; border: 4px solid rgba(255,255,255,0.4); }
        .profile-hero h2 { margin: 0 0 5px; font-size: 1.6rem; }
        .profile-hero p  { margin: 0; opacity: 0.85; font-size: 0.95rem; }
        .profile-badge { background: rgba(255,255,255,0.2); padding: 4px 14px; border-radius: 20px; font-size: 0.8rem; display: inline-block; margin-top: 8px; }

        /* ── Today's Schedule Timeline ── */
        .timeline-item {
            display: flex;
            gap: 16px;
            padding: 14px 0;
            border-bottom: 1px solid var(--border);
        }
        .timeline-time {
            min-width: 75px;
            font-weight: 700;
            font-size: 0.9rem;
            color: var(--primary);
            padding-top: 2px;
        }
        .timeline-dot {
            width: 12px; height: 12px;
            border-radius: 50%;
            background: var(--primary);
            margin-top: 5px;
            flex-shrink: 0;
        }
        .timeline-body h4 { margin: 0 0 3px; font-size: 0.95rem; }
        .timeline-body p  { margin: 0; font-size: 0.82rem; color: var(--text-muted); }

        /* ── Quick stats row ── */
        .mini-stats { display: flex; gap: 12px; margin-bottom: 20px; flex-wrap: wrap; }
        .mini-stat { background: white; border-radius: 10px; padding: 10px 18px; font-size: 0.85rem; color: var(--text-muted); box-shadow: 0 2px 8px rgba(0,0,0,0.05); }
        .mini-stat span { font-weight: 700; color: var(--text-main); margin-left: 6px; }

        @media (max-width: 900px) { .kpi-grid { grid-template-columns: 1fr 1fr; } }
        @media (max-width: 580px) { .kpi-grid { grid-template-columns: 1fr; } }
    </style>
</head>
<body>
<div class="app-container">

    <!-- ── Sidebar ── -->
    <aside class="sidebar">
        <div class="sidebar-header">
            <div class="sidebar-logo">
                <i class="fas fa-stethoscope"></i> <span>MediCore</span>
            </div>
        </div>
        <ul class="sidebar-menu">
            <li class="menu-item">
                <a href="#" class="menu-link active" onclick="switchTab('dashboard', this)">
                    <i class="fas fa-th-large"></i> <span>Dashboard</span>
                </a>
            </li>
            <li class="menu-item">
                <a href="#" class="menu-link" onclick="switchTab('appointments', this)">
                    <i class="fas fa-calendar-check"></i> <span>Appointments</span>
                </a>
            </li>
            <li class="menu-item">
                <a href="#" class="menu-link" onclick="switchTab('patients', this)">
                    <i class="fas fa-user-injured"></i> <span>My Patients</span>
                </a>
            </li>
            <li class="menu-item">
                <a href="#" class="menu-link" onclick="switchTab('profile', this)">
                    <i class="fas fa-user-md"></i> <span>My Profile</span>
                </a>
            </li>
            <li class="menu-item" style="border-top:1px solid var(--border); margin-top:auto; padding-top:10px;">
                <a href="logout.jsp" class="menu-link" style="color: var(--danger);">
                    <i class="fas fa-sign-out-alt"></i> <span>Logout</span>
                </a>
            </li>
        </ul>
    </aside>

    <!-- ── Main ── -->
    <main class="main-content">
        <header class="top-header">
            <div class="header-left">
                <button id="sidebarToggle" class="btn btn-outline" style="border:none; font-size:1.2rem;">
                    <i class="fas fa-bars"></i>
                </button>
                <h2 style="margin:0; margin-left:14px; font-size:1.3rem;" id="pageTitle">Dashboard</h2>
            </div>
            <div class="header-right" style="display:flex; align-items:center; gap:20px;">
                <!-- Notification Bell -->
                <div style="position:relative;">
                    <div style="cursor:pointer;" onclick="toggleDropdown('docNotif')">
                        <i class="fas fa-bell" style="font-size:1.2rem; color:var(--text-muted);"></i>
                        <% if(pendingApt > 0) { %>
                        <span style="position:absolute; top:-5px; right:-5px; background:var(--danger); color:white; font-size:10px; padding:2px 5px; border-radius:50%;"><%= pendingApt %></span>
                        <% } %>
                    </div>
                    <div id="docNotif" class="admin-dropdown" style="display:none; position:absolute; top:calc(100% + 14px); right:-10px; background:white; min-width:240px; box-shadow:0 10px 25px rgba(0,0,0,0.12); border-radius:10px; z-index:1000; padding:10px 0;">
                        <div style="padding:0 15px 10px; border-bottom:1px solid #eee; font-weight:600; font-size:0.9rem;">Notifications</div>
                        <% if(pendingApt > 0) { %>
                        <div style="padding:10px 15px; font-size:0.85rem; color:var(--text-main); border-bottom:1px solid #f5f5f5;">
                            <i class="fas fa-clock" style="color:#f59e0b; margin-right:8px;"></i> You have <strong><%= pendingApt %></strong> pending appointment(s)
                        </div>
                        <% } %>
                        <div style="padding:10px 15px; font-size:0.85rem; color:var(--text-muted);">
                            <i class="fas fa-check-circle" style="color:#10b981; margin-right:8px;"></i> <%= completedApt %> appointment(s) completed
                        </div>
                    </div>
                </div>
                <!-- Profile -->
                <div style="position:relative;">
                    <div style="display:flex; align-items:center; gap:10px; cursor:pointer;" onclick="toggleDropdown('docProfile')">
                        <img src="https://ui-avatars.com/api/?name=<%= java.net.URLEncoder.encode(docName, "UTF-8") %>&background=1e40af&color=fff" style="width:38px; border-radius:50%;" alt="Dr">
                        <div>
                            <p style="margin:0; font-weight:600; font-size:0.85rem;">Dr. <%= docName %></p>
                            <p style="margin:0; font-size:0.72rem; color:var(--text-muted);"><%= docSpec %> <i class="fas fa-chevron-down" style="font-size:0.6rem;"></i></p>
                        </div>
                    </div>
                    <div id="docProfile" class="admin-dropdown" style="display:none; position:absolute; top:calc(100% + 10px); right:0; background:white; min-width:175px; box-shadow:0 10px 25px rgba(0,0,0,0.12); border-radius:10px; z-index:1000; padding:5px 0;">
                        <a href="#" onclick="switchTab('profile', null); closeAllDropdowns();" style="display:block; padding:10px 15px; text-decoration:none; color:var(--text-main); font-size:0.88rem;"><i class="fas fa-user-circle" style="width:18px; color:var(--primary);"></i> My Profile</a>
                        <div style="height:1px; background:#eee; margin:4px 0;"></div>
                        <a href="logout.jsp" style="display:block; padding:10px 15px; text-decoration:none; color:var(--danger); font-size:0.88rem;"><i class="fas fa-sign-out-alt" style="width:18px;"></i> Logout</a>
                    </div>
                </div>
            </div>
        </header>

        <div class="content-body" style="overflow-y:auto;">

            <!-- ════════════════════════════════════════ TAB 1: DASHBOARD ══ -->
            <div class="tab-content active" id="tab-dashboard">

                <!-- Banner -->
                <img src="img/doctor_banner_1774160508100.png" alt="Doctor" style="width:100%; height:200px; object-fit:cover; object-position:center; border-radius:16px; box-shadow:var(--shadow-soft); margin-bottom:24px; animation:fadeIn 0.7s ease;">

                <!-- KPI Cards -->
                <div class="kpi-grid stagger-container">
                    <div class="kpi-card">
                        <div class="kpi-icon" style="background:rgba(30,64,175,0.1); color:#1e40af;"><i class="fas fa-calendar-alt"></i></div>
                        <div>
                            <h3 class="counter-anim" data-target="<%= totalApt %>">0</h3>
                            <p>Total Appointments</p>
                        </div>
                    </div>
                    <div class="kpi-card">
                        <div class="kpi-icon" style="background:rgba(245,158,11,0.1); color:#d97706;"><i class="fas fa-hourglass-half"></i></div>
                        <div>
                            <h3 class="counter-anim" data-target="<%= pendingApt %>">0</h3>
                            <p>Pending Review</p>
                        </div>
                    </div>
                    <div class="kpi-card">
                        <div class="kpi-icon" style="background:rgba(16,185,129,0.1); color:#059669;"><i class="fas fa-check-double"></i></div>
                        <div>
                            <h3 class="counter-anim" data-target="<%= completedApt %>">0</h3>
                            <p>Completed</p>
                        </div>
                    </div>
                    <div class="kpi-card">
                        <div class="kpi-icon" style="background:rgba(139,92,246,0.1); color:#7c3aed;"><i class="fas fa-users"></i></div>
                        <div>
                            <h3 class="counter-anim" data-target="<%= totalPat %>">0</h3>
                            <p>Unique Patients</p>
                        </div>
                    </div>
                </div>

                <!-- Today's Schedule -->
                <div class="glass-panel" style="margin-bottom:22px;">
                    <div style="display:flex; align-items:center; justify-content:space-between; margin-bottom:18px;">
                        <h3 style="margin:0; font-size:1.1rem;"><i class="fas fa-calendar-day" style="color:var(--primary); margin-right:8px;"></i>Today's Schedule</h3>
                        <span class="badge badge-primary" id="todayDate"></span>
                    </div>
                    <%
                        PreparedStatement pstToday = null; ResultSet rsToday = null;
                        boolean hasToday = false;
                        try {
                            pstToday = conn.prepareStatement(
                                "SELECT a.appointment_time, a.status, p.full_name " +
                                "FROM appointment a JOIN patient p ON a.patient_id=p.patient_id " +
                                "WHERE a.doctor_id=? AND a.appointment_date=CURDATE() ORDER BY a.appointment_time");
                            pstToday.setInt(1, docId);
                            rsToday = pstToday.executeQuery();
                            while(rsToday.next()) {
                                hasToday = true;
                                String rawT = rsToday.getString("appointment_time");
                                String displayT = rawT;
                                try {
                                    java.text.SimpleDateFormat inFmt = new java.text.SimpleDateFormat("HH:mm:ss");
                                    java.text.SimpleDateFormat outFmt = new java.text.SimpleDateFormat("h:mm a");
                                    displayT = outFmt.format(inFmt.parse(rawT));
                                } catch(Exception ex){}
                                String tStat = rsToday.getString("status");
                    %>
                    <div class="timeline-item">
                        <div class="timeline-time"><%= displayT %></div>
                        <div class="timeline-dot" style="background:<%= "COMPLETED".equals(tStat) ? "#10b981" : "PENDING".equals(tStat) ? "#f59e0b" : "#3b82f6" %>;"></div>
                        <div class="timeline-body">
                            <h4><%= rsToday.getString("full_name") %></h4>
                            <p><span class="status-chip chip-<%= tStat %>"><%= tStat %></span></p>
                        </div>
                    </div>
                    <%  } } catch(Exception e){ e.printStackTrace(); }
                        finally { if(rsToday!=null)rsToday.close(); if(pstToday!=null)pstToday.close(); }
                        if(!hasToday) { %>
                    <div style="text-align:center; padding:30px; color:var(--text-muted);">
                        <i class="fas fa-calendar-check" style="font-size:2.5rem; opacity:0.3; margin-bottom:10px; display:block;"></i>
                        <p>No appointments scheduled for today.</p>
                    </div>
                    <% } %>
                </div>

                <!-- Recent Appointments mini list -->
                <div class="glass-panel">
                    <div style="display:flex; align-items:center; justify-content:space-between; margin-bottom:16px;">
                        <h3 style="margin:0; font-size:1.1rem;"><i class="fas fa-history" style="color:var(--primary); margin-right:8px;"></i>Recent Appointments</h3>
                        <a href="#" onclick="switchTab('appointments', null)" style="font-size:0.85rem; color:var(--primary); text-decoration:none; font-weight:500;">View All →</a>
                    </div>
                    <%
                        PreparedStatement pstRecent = null; ResultSet rsRecent = null;
                        try {
                            pstRecent = conn.prepareStatement(
                                "SELECT a.appointment_date, a.appointment_time, a.status, p.full_name " +
                                "FROM appointment a JOIN patient p ON a.patient_id=p.patient_id " +
                                "WHERE a.doctor_id=? ORDER BY a.appointment_date DESC, a.appointment_time DESC LIMIT 5");
                            pstRecent.setInt(1, docId);
                            rsRecent = pstRecent.executeQuery();
                            boolean any = false;
                            while(rsRecent.next()) {
                                any = true;
                                String rStat = rsRecent.getString("status");
                    %>
                    <div class="apt-card status-<%= rStat %>">
                        <img class="apt-avatar" src="https://ui-avatars.com/api/?name=<%= java.net.URLEncoder.encode(rsRecent.getString("full_name"), "UTF-8") %>&background=e0e7ff&color=4f46e5" alt="P">
                        <div class="apt-info">
                            <h4><%= rsRecent.getString("full_name") %></h4>
                            <p><span class="status-chip chip-<%= rStat %>"><%= rStat %></span></p>
                        </div>
                        <div class="apt-time">
                            <div class="time-big"><%= rsRecent.getString("appointment_time").substring(0,5) %></div>
                            <div class="date-sm"><%= rsRecent.getString("appointment_date") %></div>
                        </div>
                    </div>
                    <% }
                            if(!any) { %>
                    <p style="color:var(--text-muted); text-align:center; padding:20px;">No past appointments found.</p>
                    <% }
                        } catch(Exception e){ e.printStackTrace(); }
                        finally { if(rsRecent!=null)rsRecent.close(); if(pstRecent!=null)pstRecent.close(); }
                    %>
                </div>
            </div><!-- /tab-dashboard -->

            <!-- ════════════════════════════════════════ TAB 2: APPOINTMENTS ══ -->
            <div class="tab-content" id="tab-appointments">
                <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:20px;">
                    <h3 style="margin:0;">All Appointments</h3>
                    <div style="display:flex; gap:10px; flex-wrap:wrap;">
                        <button class="btn btn-outline" style="font-size:0.85rem;" onclick="filterApt('ALL')">All</button>
                        <button class="btn btn-outline" style="font-size:0.85rem; color:#f59e0b; border-color:#f59e0b;" onclick="filterApt('PENDING')">Pending</button>
                        <button class="btn btn-outline" style="font-size:0.85rem; color:#10b981; border-color:#10b981;" onclick="filterApt('COMPLETED')">Completed</button>
                        <button class="btn btn-outline" style="font-size:0.85rem; color:#3b82f6; border-color:#3b82f6;" onclick="filterApt('CONFIRMED')">Confirmed</button>
                    </div>
                </div>

                <div id="aptListAll">
                <%
                    PreparedStatement pstAll = null; ResultSet rsAll = null;
                    try {
                        pstAll = conn.prepareStatement(
                            "SELECT a.appointment_id, a.appointment_date, a.appointment_time, a.status, a.symptoms, p.full_name " +
                            "FROM appointment a JOIN patient p ON a.patient_id=p.patient_id " +
                            "WHERE a.doctor_id=? ORDER BY a.appointment_date DESC, a.appointment_time DESC");
                        pstAll.setInt(1, docId);
                        rsAll = pstAll.executeQuery();
                        boolean anyAll = false;
                        while(rsAll.next()) {
                            anyAll = true;
                            String aStat = rsAll.getString("status");
                            String aSymp = rsAll.getString("symptoms");
                            if(aSymp == null) aSymp = "—";
                            String rawAT = rsAll.getString("appointment_time");
                            String dispAT = rawAT;
                            try {
                                java.text.SimpleDateFormat i2 = new java.text.SimpleDateFormat("HH:mm:ss");
                                java.text.SimpleDateFormat o2 = new java.text.SimpleDateFormat("h:mm a");
                                dispAT = o2.format(i2.parse(rawAT));
                            } catch(Exception ex){}
                %>
                <div class="apt-card status-<%= aStat %>" data-status="<%= aStat %>">
                    <img class="apt-avatar" src="https://ui-avatars.com/api/?name=<%= java.net.URLEncoder.encode(rsAll.getString("full_name"), "UTF-8") %>&background=e0e7ff&color=4f46e5" alt="P">
                    <div class="apt-info">
                        <h4><%= rsAll.getString("full_name") %></h4>
                        <p style="font-size:0.8rem; color:var(--text-muted);">Symptoms: <%= aSymp %></p>
                    </div>
                    <div class="apt-time">
                        <div class="time-big"><%= dispAT %></div>
                        <div class="date-sm"><%= rsAll.getString("appointment_date") %></div>
                        <span class="status-chip chip-<%= aStat %>" style="margin-top:6px; display:inline-block;"><%= aStat %></span>
                    </div>
                </div>
                <% }
                        if(!anyAll) { %>
                <div style="text-align:center; padding:40px; color:var(--text-muted);">
                    <i class="fas fa-calendar-times" style="font-size:3rem; opacity:0.3; display:block; margin-bottom:12px;"></i>
                    <p>No appointments assigned yet.</p>
                </div>
                <% }
                    } catch(Exception e){ e.printStackTrace(); }
                    finally { if(rsAll!=null)rsAll.close(); if(pstAll!=null)pstAll.close(); }
                %>
                </div>
            </div><!-- /tab-appointments -->

            <!-- ════════════════════════════════════════ TAB 3: MY PATIENTS ══ -->
            <div class="tab-content" id="tab-patients">
                <h3 style="margin-bottom:20px;">My Patient List</h3>
                <div style="display: grid; grid-template-columns: repeat(auto-fill, minmax(260px, 1fr)); gap: 18px;">
                <%
                    PreparedStatement pstPat = null; ResultSet rsPat = null;
                    try {
                        pstPat = conn.prepareStatement(
                            "SELECT DISTINCT p.patient_id, p.full_name, p.gender, p.blood_group, p.phone, p.email " +
                            "FROM patient p JOIN appointment a ON p.patient_id=a.patient_id " +
                            "WHERE a.doctor_id=? ORDER BY p.full_name");
                        pstPat.setInt(1, docId);
                        rsPat = pstPat.executeQuery();
                        boolean anyPat = false;
                        while(rsPat.next()) {
                            anyPat = true;
                            String bg = rsPat.getString("blood_group");
                            if(bg == null) bg = "?";
                %>
                <div class="glass-panel" style="padding:20px; text-align:center;">
                    <img src="https://ui-avatars.com/api/?name=<%= java.net.URLEncoder.encode(rsPat.getString("full_name"), "UTF-8") %>&background=dbeafe&color=1e40af&size=80" style="width:70px; height:70px; border-radius:50%; margin-bottom:12px;" alt="P">
                    <h4 style="margin:0 0 5px;"><%= rsPat.getString("full_name") %></h4>
                    <p style="margin:0 0 10px; font-size:0.82rem; color:var(--text-muted);"><%= rsPat.getString("gender") %></p>
                    <div style="display:flex; justify-content:center; gap:8px; margin-bottom:10px; flex-wrap:wrap;">
                        <span style="background:rgba(239,68,68,0.1); color:#dc2626; padding:3px 10px; border-radius:20px; font-size:0.78rem; font-weight:600;"><i class="fas fa-tint"></i> <%= bg %></span>
                    </div>
                    <div style="font-size:0.8rem; color:var(--text-muted); text-align:left; border-top:1px solid var(--border); padding-top:10px; margin-top:5px;">
                        <div><i class="fas fa-phone" style="width:16px; color:var(--primary);"></i> <%= rsPat.getString("phone") %></div>
                        <div style="margin-top:4px;"><i class="fas fa-envelope" style="width:16px; color:var(--primary);"></i> <%= rsPat.getString("email") %></div>
                    </div>
                </div>
                <% }
                        if(!anyPat) { %>
                <div style="text-align:center; padding:50px; color:var(--text-muted); grid-column:1/-1;">
                    <i class="fas fa-user-friends" style="font-size:3rem; opacity:0.3; display:block; margin-bottom:12px;"></i>
                    <p>No patients assigned yet.</p>
                </div>
                <% }
                    } catch(Exception e){ e.printStackTrace(); }
                    finally { if(rsPat!=null)rsPat.close(); if(pstPat!=null)pstPat.close(); }
                %>
                </div>
            </div><!-- /tab-patients -->

            <!-- ════════════════════════════════════════ TAB 4: MY PROFILE ══ -->
            <div class="tab-content" id="tab-profile">
                <!-- Profile Hero Card -->
                <div class="profile-hero">
                    <img src="https://ui-avatars.com/api/?name=<%= java.net.URLEncoder.encode(docName, "UTF-8") %>&background=ffffff30&color=fff&size=90" alt="Doctor">
                    <div>
                        <h2>Dr. <%= docName %></h2>
                        <p><i class="fas fa-stethoscope" style="margin-right:6px;"></i><%= docSpec %></p>
                        <span class="profile-badge"><i class="fas fa-clock" style="margin-right:5px;"></i><%= docAvail %></span>
                    </div>
                </div>

                <!-- Info Grid -->
                <div style="display:grid; grid-template-columns:1fr 1fr; gap:20px; margin-bottom:25px;">
                    <div class="glass-panel">
                        <h4 style="margin:0 0 15px; font-size:1rem; color:var(--primary);"><i class="fas fa-id-card" style="margin-right:8px;"></i>Contact Details</h4>
                        <div style="display:flex; flex-direction:column; gap:10px;">
                            <div style="display:flex; align-items:center; gap:10px;">
                                <i class="fas fa-envelope" style="width:20px; color:var(--text-muted);"></i>
                                <span style="font-size:0.9rem;"><%= docEmail %></span>
                            </div>
                            <div style="display:flex; align-items:center; gap:10px;">
                                <i class="fas fa-phone" style="width:20px; color:var(--text-muted);"></i>
                                <span style="font-size:0.9rem;"><%= docPhone %></span>
                            </div>
                            <div style="display:flex; align-items:center; gap:10px;">
                                <i class="fas fa-user" style="width:20px; color:var(--text-muted);"></i>
                                <span style="font-size:0.9rem;">@<%= username %></span>
                            </div>
                        </div>
                    </div>
                    <div class="glass-panel">
                        <h4 style="margin:0 0 15px; font-size:1rem; color:var(--primary);"><i class="fas fa-chart-bar" style="margin-right:8px;"></i>Statistics</h4>
                        <div style="display:flex; flex-direction:column; gap:10px;">
                            <div style="display:flex; justify-content:space-between; align-items:center;">
                                <span style="font-size:0.88rem; color:var(--text-muted);">Total Appointments</span>
                                <strong><%= totalApt %></strong>
                            </div>
                            <div style="display:flex; justify-content:space-between; align-items:center;">
                                <span style="font-size:0.88rem; color:var(--text-muted);">Completed</span>
                                <strong style="color:#059669;"><%= completedApt %></strong>
                            </div>
                            <div style="display:flex; justify-content:space-between; align-items:center;">
                                <span style="font-size:0.88rem; color:var(--text-muted);">Pending</span>
                                <strong style="color:#d97706;"><%= pendingApt %></strong>
                            </div>
                            <div style="display:flex; justify-content:space-between; align-items:center;">
                                <span style="font-size:0.88rem; color:var(--text-muted);">Unique Patients</span>
                                <strong><%= totalPat %></strong>
                            </div>
                            <div style="display:flex; justify-content:space-between; align-items:center;">
                                <span style="font-size:0.88rem; color:var(--text-muted);">Consultation Fee</span>
                                <strong>₹<%= String.format("%.0f", docFee) %></strong>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- Availability & Fee -->
                <div class="glass-panel">
                    <h4 style="margin:0 0 15px; font-size:1rem; color:var(--primary);"><i class="fas fa-clock" style="margin-right:8px;"></i>Schedule & Fees</h4>
                    <div style="display:flex; gap:20px; flex-wrap:wrap;">
                        <div style="background:rgba(30,64,175,0.06); border-radius:12px; padding:16px 22px; flex:1; min-width:160px;">
                            <p style="margin:0 0 5px; font-size:0.8rem; color:var(--text-muted); text-transform:uppercase; letter-spacing:0.05em;">Availability</p>
                            <h3 style="margin:0; font-size:1.2rem; color:#1e40af;"><i class="fas fa-clock" style="margin-right:8px; font-size:1rem;"></i><%= docAvail %></h3>
                        </div>
                        <div style="background:rgba(16,185,129,0.06); border-radius:12px; padding:16px 22px; flex:1; min-width:160px;">
                            <p style="margin:0 0 5px; font-size:0.8rem; color:var(--text-muted); text-transform:uppercase; letter-spacing:0.05em;">Consultation Fee</p>
                            <h3 style="margin:0; font-size:1.2rem; color:#059669;"><i class="fas fa-rupee-sign" style="margin-right:8px; font-size:1rem;"></i><%= String.format("%.0f", docFee) %></h3>
                        </div>
                        <div style="background:rgba(139,92,246,0.06); border-radius:12px; padding:16px 22px; flex:1; min-width:160px;">
                            <p style="margin:0 0 5px; font-size:0.8rem; color:var(--text-muted); text-transform:uppercase; letter-spacing:0.05em;">Specialization</p>
                            <h3 style="margin:0; font-size:1.2rem; color:#7c3aed;"><i class="fas fa-stethoscope" style="margin-right:8px; font-size:1rem;"></i><%= docSpec %></h3>
                        </div>
                    </div>
                    <p style="margin:15px 0 0; font-size:0.82rem; color:var(--text-muted);"><i class="fas fa-info-circle" style="margin-right:5px;"></i>To update your profile details, please contact the admin.</p>
                </div>

                <!-- Logout -->
                <div style="margin-top:20px;">
                    <a href="logout.jsp" class="btn btn-outline" style="color:var(--danger); border-color:var(--danger); gap:8px;">
                        <i class="fas fa-sign-out-alt"></i> Logout
                    </a>
                </div>
            </div><!-- /tab-profile -->

        </div><!-- /content-body -->
    </main>
</div>

<% if(conn != null) try { conn.close(); } catch(Exception e){} %>

<script src="js/app.js"></script>
<script>
    // ── Tab Switching ──
    function switchTab(tabId, clickedLink) {
        document.querySelectorAll('.tab-content').forEach(t => t.classList.remove('active'));
        document.getElementById('tab-' + tabId).classList.add('active');
        document.querySelectorAll('.menu-link').forEach(l => l.classList.remove('active'));
        if (clickedLink) clickedLink.classList.add('active');
        const titles = {dashboard:'Dashboard', appointments:'Appointments', patients:'My Patients', profile:'My Profile'};
        document.getElementById('pageTitle').textContent = titles[tabId] || tabId;
    }

    // ── Appointment Filter ──
    function filterApt(status) {
        document.querySelectorAll('#aptListAll .apt-card').forEach(card => {
            card.style.display = (status === 'ALL' || card.dataset.status === status) ? 'flex' : 'none';
        });
    }

    // ── Close All Dropdowns ──
    function closeAllDropdowns() {
        document.querySelectorAll('.admin-dropdown').forEach(d => d.style.display = 'none');
    }

    // ── Today's Date Badge ──
    document.addEventListener('DOMContentLoaded', () => {
        const el = document.getElementById('todayDate');
        if (el) {
            const now = new Date();
            el.textContent = now.toLocaleDateString('en-IN', {weekday:'long', day:'numeric', month:'long', year:'numeric'});
        }
    });
</script>
</body>
</html>
