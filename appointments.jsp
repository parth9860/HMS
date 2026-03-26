<%@ page import="java.sql.*, utils.DBConnection" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>HMS | Appointment Booking</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="css/style.css">
    <!-- FullCalendar for Booking UI -->
    <script src='https://cdn.jsdelivr.net/npm/fullcalendar@6.1.11/index.global.min.js'></script>
    <style>
        .appointments-container {
            display: grid;
            grid-template-columns: 2fr 1fr;
            gap: 30px;
            padding-bottom: 40px;
        }

        .apt-ticket {
            background: #ffffff;
            border-radius: 20px;
            box-shadow: 0 10px 40px rgba(0, 123, 255, 0.08);
            display: flex;
            overflow: hidden;
            margin-bottom: 20px;
            transition: all 0.3s cubic-bezier(0.175, 0.885, 0.32, 1.275);
            position: relative;
            border: 1px solid rgba(0, 123, 255, 0.1);
        }

        .apt-ticket:hover {
            transform: translateY(-8px);
            box-shadow: 0 20px 50px rgba(0, 123, 255, 0.15);
        }

        .apt-time-badge {
            background: linear-gradient(135deg, var(--primary), #0056b3);
            color: white;
            padding: 20px;
            display: flex;
            flex-direction: column;
            justify-content: center;
            align-items: center;
            min-width: 120px;
            text-align: center;
        }
        
        .apt-time-badge h2 { margin: 0; font-size: 1.8rem; font-weight: 700; line-height: 1; }
        .apt-time-badge p { margin: 5px 0 0; font-size: 0.9rem; opacity: 0.9; }

        .apt-content {
            padding: 20px 25px;
            flex: 1;
            display: flex;
            flex-direction: column;
            justify-content: space-between;
        }

        .apt-header {
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
            margin-bottom: 15px;
        }

        .apt-status {
            padding: 5px 12px;
            border-radius: 20px;
            font-size: 0.8rem;
            font-weight: 600;
            background: rgba(40, 167, 69, 0.1);
            color: #28a745;
        }

        .apt-users {
            display: flex;
            align-items: center;
            gap: 20px;
        }

        .user-block { display: flex; align-items: center; gap: 12px; }
        
        .user-block img {
            width: 45px; height: 45px;
            border-radius: 50%;
            border: 2px solid white;
            box-shadow: 0 4px 10px rgba(0,0,0,0.1);
        }

        .user-info h4 { margin: 0; font-size: 1.05rem; color: var(--text-main); }
        .user-info p { margin: 0; font-size: 0.85rem; color: var(--text-muted); }

        .vs-divider {
            color: #ccc;
            font-size: 0.9rem;
            font-weight: bold;
            font-style: italic;
        }

        /* Booking Form Refinements */
        .glass-booking-card {
            background: white;
            border-radius: 20px;
            padding: 30px;
            box-shadow: 0 15px 35px rgba(0,0,0,0.05);
            border: 1px solid rgba(0,0,0,0.05);
            position: sticky;
            top: 20px;
        }

        .glass-booking-card h3 {
            margin-top: 0;
            font-size: 1.4rem;
            color: var(--primary-dark);
            margin-bottom: 25px;
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .fancy-input {
            border: 2px solid #f0f0f0;
            border-radius: 12px;
            padding: 12px 15px;
            transition: all 0.3s;
            font-size: 0.95rem;
        }

        .fancy-input:focus {
            border-color: var(--primary);
            box-shadow: 0 0 0 4px rgba(0, 123, 255, 0.1);
        }

        .time-slots-grid {
            display: grid;
            grid-template-columns: repeat(3, 1fr);
            gap: 10px;
        }

        .slot-btn {
            border: 2px solid #e9ecef;
            background: transparent;
            border-radius: 10px;
            padding: 10px 0;
            color: var(--text-main);
            font-weight: 500;
            cursor: pointer;
            transition: all 0.2s;
        }

        .slot-btn:hover {
            border-color: var(--primary);
            color: var(--primary);
            background: rgba(0, 123, 255, 0.05);
        }

        .slot-btn.selected {
            background: var(--primary);
            border-color: var(--primary);
            color: white;
            transform: scale(1.05);
            box-shadow: 0 5px 15px rgba(0, 123, 255, 0.3);
        }

        .ticket-action { flex:1; border:none; background:transparent; padding: 0 20px; color: var(--text-muted); cursor:pointer; transition:all 0.2s; font-size: 1.1rem; }
        .ticket-action:hover { background: #f8f9fa; color: var(--primary); }
        .ticket-action.cancel:hover { color: var(--danger); background: #fff5f5; }

        @media (max-width: 1024px) {
            .appointments-container { grid-template-columns: 1fr; }
            .glass-booking-card { position: static; }
        }
    </style>
</head>
<body>

    <div class="app-container">
        <aside class="sidebar">
            <div class="sidebar-header">
                <div class="sidebar-logo">
                    <i class="fas fa-hospital"></i> <span>MediCore</span>
                </div>
            </div>
            <ul class="sidebar-menu">
                <li class="menu-item"><a href="dashboard.jsp" class="menu-link"><i class="fas fa-th-large"></i> <span>Dashboard</span></a></li>
                <li class="menu-item"><a href="patients.jsp" class="menu-link"><i class="fas fa-user-injured"></i> <span>Patients</span></a></li>
                <li class="menu-item"><a href="doctors.jsp" class="menu-link"><i class="fas fa-user-md"></i> <span>Doctors</span></a></li>
                <li class="menu-item"><a href="appointments.jsp" class="menu-link active"><i class="fas fa-calendar-check"></i> <span>Appointments</span></a></li>
                <li class="menu-item"><a href="billing.jsp" class="menu-link"><i class="fas fa-file-invoice-dollar"></i> <span>Billing</span></a></li>
            </ul>
        </aside>

        <main class="main-content">
            <header class="top-header">
                <div class="header-left">
                    <button id="sidebarToggle" class="btn btn-outline" style="border:none; font-size: 1.2rem;">
                        <i class="fas fa-bars"></i>
                    </button>
                    <h2 style="margin:0; margin-left:15px; font-size: 1.4rem;">Live Appointments</h2>
                </div>
                <div class="header-right" style="display:flex; align-items:center; gap:20px;">
                    <!-- Notification Dropdown -->
                    <div class="dropdown-wrapper" style="position:relative;">
                        <div style="position:relative; cursor:pointer;" onclick="this.nextElementSibling.classList.toggle('show')">
                            <i class="fas fa-bell" style="font-size: 1.2rem; color: var(--text-muted);"></i>
                            <span style="position:absolute; top:-5px; right:-5px; background:var(--danger); color:white; font-size:10px; padding:2px 5px; border-radius:50%;">3</span>
                        </div>
                        <div class="dropdown-menu" style="display:none; position:absolute; top:calc(100% + 15px); right:-10px; background:white; min-width:250px; box-shadow:0 10px 25px rgba(0,0,0,0.1); border-radius:8px; z-index:1000; padding:10px 0;">
                            <div style="padding:0 15px 10px; border-bottom:1px solid #eee; font-weight:600; font-size:0.9rem;">Notifications</div>
                            <a href="#" style="display:block; padding:10px 15px; text-decoration:none; color:var(--text-main); font-size:0.85rem; border-bottom:1px solid #f5f5f5;">New appointment booked.</a>
                            <a href="#" style="display:block; padding:10px 15px; text-decoration:none; color:var(--text-main); font-size:0.85rem; border-bottom:1px solid #f5f5f5;">Server backup complete.</a>
                            <a href="#" style="display:block; padding:10px 15px; text-decoration:none; color:var(--primary); font-size:0.85rem; text-align:center; font-weight:500;">View All</a>
                        </div>
                    </div>
                    
                    <!-- Profile Dropdown -->
                    <div class="dropdown-wrapper" style="position:relative;">
                        <div class="user-profile" style="display:flex; align-items:center; gap:10px; cursor: pointer;" onclick="this.nextElementSibling.classList.toggle('show')">
                            <img src="https://ui-avatars.com/api/?name=Admin+User&background=0D8ABC&color=fff" alt="Admin" style="width:40px; border-radius:50%;">
                            <div>
                                <p style="margin:0; font-weight:600; font-size:0.9rem;">Admin User</p>
                                <p style="margin:0; font-size:0.75rem; color:var(--text-muted);">Administrator <i class="fas fa-chevron-down" style="font-size:0.7rem; margin-left:3px;"></i></p>
                            </div>
                        </div>
                        <div class="dropdown-menu" style="display:none; position:absolute; top:calc(100% + 10px); right:0; background:white; min-width:180px; box-shadow:0 10px 25px rgba(0,0,0,0.1); border-radius:8px; z-index:1000; padding:5px 0;">
                            <a href="#" style="display:block; padding:10px 15px; text-decoration:none; color:var(--text-main); font-size:0.9rem;"><i class="fas fa-user-circle" style="width:20px; color:var(--primary);"></i> My Profile</a>
                            <a href="#" style="display:block; padding:10px 15px; text-decoration:none; color:var(--text-main); font-size:0.9rem;"><i class="fas fa-cog" style="width:20px; color:var(--primary);"></i> Settings</a>
                            <div style="height:1px; background:#eee; margin:5px 0;"></div>
                            <a href="logout.jsp" style="display:block; padding:10px 15px; text-decoration:none; color:var(--danger); font-size:0.9rem;"><i class="fas fa-sign-out-alt" style="width:20px;"></i> Logout</a>
                        </div>
                    </div>
                </div>
            </header>

            <div class="content-body" style="overflow-y: auto;">
                
                <div class="appointments-container stagger-container">
                    
                    <!-- Left: Stunning Ticket List -->
                    <div class="apt-list">
                        <h3 style="margin-top:0; margin-bottom: 25px; color: var(--text-main); font-weight: 600;"><i class="fas fa-stream" style="color:var(--primary);"></i> Upcoming Schedule</h3>
                        
                        <%
                            Connection connApt = null;
                            PreparedStatement pstEvt = null;
                            ResultSet rsEvt = null;
                            try {
                                connApt = DBConnection.getConnection();
                                String sql = "SELECT a.appointment_id, a.appointment_date, a.appointment_time, a.status, " + 
                                             "p.full_name as pName, d.full_name as dName, d.specialization as dSpec " + 
                                             "FROM appointment a " + 
                                             "JOIN patient p on a.patient_id = p.patient_id " +
                                             "JOIN doctor d on a.doctor_id = d.doctor_id ORDER BY a.appointment_date DESC, a.appointment_time ASC LIMIT 10";
                                pstEvt = connApt.prepareStatement(sql);
                                rsEvt = pstEvt.executeQuery();
                                int delay = 1;
                                
                                while(rsEvt.next()) {
                                    String rawTime = rsEvt.getString("appointment_time");
                                    String printTime = "00:00";
                                    String ampm = "AM";
                                    try {
                                        java.text.SimpleDateFormat sdfIn = new java.text.SimpleDateFormat("HH:mm:ss");
                                        java.text.SimpleDateFormat sdfOut = new java.text.SimpleDateFormat("h:mm");
                                        java.text.SimpleDateFormat sdfAmPm = new java.text.SimpleDateFormat("a");
                                        java.util.Date d = sdfIn.parse(rawTime);
                                        printTime = sdfOut.format(d);
                                        ampm = sdfAmPm.format(d);
                                    } catch(Exception e){}
                        %>

                        <div class="apt-ticket animate-slide-up" style="animation-delay: 0.<%= delay++ %>s;">
                            <!-- Time Badge -->
                            <div class="apt-time-badge">
                                <h2><%= printTime %></h2>
                                <p><%= ampm %></p>
                                <div style="margin-top: 10px; font-size: 0.8rem; font-weight: 600; background: rgba(255,255,255,0.2); padding: 3px 8px; border-radius: 10px;">
                                    <%= rsEvt.getDate("appointment_date") %>
                                </div>
                            </div>
                            <!-- Content Details -->
                            <div class="apt-content">
                                <div class="apt-header">
                                    <span style="font-weight:600; color:var(--text-muted); font-size: 0.9rem;">#APT-00<%= rsEvt.getInt("appointment_id") %></span>
                                    <span class="apt-status"><i class="fas fa-check-circle"></i> <%= rsEvt.getString("status") %></span>
                                </div>
                                
                                <div class="apt-users">
                                    <div class="user-block">
                                        <img src="https://ui-avatars.com/api/?name=<%= java.net.URLEncoder.encode(rsEvt.getString("pName"), "UTF-8") %>&background=e0e7ff&color=4f46e5" alt="Patient">
                                        <div class="user-info">
                                            <h4><%= rsEvt.getString("pName") %></h4>
                                            <p>Patient</p>
                                        </div>
                                    </div>
                                    
                                    <span class="vs-divider"><i class="fas fa-arrow-right" style="color:var(--primary); opacity:0.5;"></i></span>
                                    
                                    <div class="user-block">
                                        <img src="https://ui-avatars.com/api/?name=<%= java.net.URLEncoder.encode(rsEvt.getString("dName"), "UTF-8") %>&background=dcfce7&color=16a34a" alt="Doctor">
                                        <div class="user-info">
                                            <h4>Dr. <%= rsEvt.getString("dName") %></h4>
                                            <p><%= rsEvt.getString("dSpec") %></p>
                                        </div>
                                    </div>
                                </div>
                            </div>
                            
                            <!-- Actions -->
                            <div style="display:flex; flex-direction:column; border-left: 1px solid #f0f0f0;">
                                <button class="ticket-action" title="View Details"><i class="fas fa-eye"></i></button>
                                <button class="ticket-action" title="Reschedule"><i class="fas fa-calendar-alt"></i></button>
                                <button class="ticket-action cancel" title="Cancel"><i class="fas fa-times"></i></button>
                            </div>
                        </div>
                        <%
                                }
                            } catch(Exception e) { e.printStackTrace(); }
                        %>

                        <!-- Empty state if no events -->
                        <div class="apt-ticket" style="border: 2px dashed #cbd5e1; background: transparent; box-shadow: none; display: flex; align-items: center; justify-content: center; padding: 40px; color: #94a3b8; flex-direction: column;">
                            <i class="fas fa-calendar-times" style="font-size: 3rem; margin-bottom: 15px; opacity: 0.5;"></i>
                            <h3>No more upcoming appointments</h3>
                        </div>

                    </div>

                    <!-- Right: Sticky Booking Form -->
                    <div class="booking-panel animate-slide-up" style="animation-delay: 0.3s;">
                        <div class="glass-booking-card">
                            <h3>
                                <div style="background:var(--primary); color:white; width: 40px; height: 40px; border-radius: 12px; display:flex; align-items:center; justify-content:center; box-shadow: 0 4px 10px rgba(0,123,255,0.3);">
                                    <i class="fas fa-bolt"></i>
                                </div>
                                Quick Book
                            </h3>
                            
                            <form id="bookingForm" action="appointmentController" method="POST">
                                <input type="hidden" name="action" value="book">
                                
                                <div class="form-group">
                                    <label class="form-label" style="font-weight:600;">Select Patient</label>
                                    <select class="form-control fancy-input" name="patient_id" required>
                                        <option value="">-- Search Directory --</option>
                                        <%
                                            PreparedStatement pstPat = null;
                                            PreparedStatement pstDoc = null;
                                            ResultSet rsPat = null;
                                            ResultSet rsDoc = null;
                                            try {
                                                pstPat = connApt.prepareStatement("SELECT patient_id, full_name FROM patient ORDER BY full_name");
                                                rsPat = pstPat.executeQuery();
                                                while(rsPat.next()) {
                                        %>
                                        <option value="<%= rsPat.getInt("patient_id") %>"><%= rsPat.getString("full_name") %></option>
                                        <%      } 
                                            } catch(Exception e) {} finally { if(rsPat!=null) rsPat.close(); if(pstPat!=null) pstPat.close(); }
                                        %>
                                    </select>
                                </div>
                                
                                <div class="form-group">
                                    <label class="form-label" style="font-weight:600;">Assign Doctor</label>
                                    <select class="form-control fancy-input" name="doctor_id" required>
                                        <option value="">-- Available Specialists --</option>
                                        <%
                                            try {
                                                pstDoc = connApt.prepareStatement("SELECT doctor_id, full_name, specialization FROM doctor ORDER BY full_name");
                                                rsDoc = pstDoc.executeQuery();
                                                while(rsDoc.next()) {
                                        %>
                                        <option value="<%= rsDoc.getInt("doctor_id") %>">Dr. <%= rsDoc.getString("full_name") %> (<%= rsDoc.getString("specialization") %>)</option>
                                        <%      } 
                                            } catch(Exception e) {} finally { if(rsDoc!=null) rsDoc.close(); if(pstDoc!=null) pstDoc.close(); if(connApt!=null) connApt.close();}
                                        %>
                                    </select>
                                </div>

                                <div class="form-group" style="margin-top: 25px;">
                                    <label class="form-label" style="font-weight:600;">Date</label>
                                    <input type="date" name="appointment_date" id="bookingDate" class="form-control fancy-input" required>
                                </div>

                                <div class="form-group" style="margin-top: 25px;">
                                    <label class="form-label" style="font-weight:600;">Time Slot</label>
                                    <input type="hidden" name="appointment_time" id="selectedTime" required>
                                    <div class="time-slots-grid">
                                        <button type="button" class="slot-btn" onclick="selectTime(this, '09:00:00')">09:00 AM</button>
                                        <button type="button" class="slot-btn" onclick="selectTime(this, '10:00:00')">10:00 AM</button>
                                        <button type="button" class="slot-btn" onclick="selectTime(this, '11:00:00')">11:00 AM</button>
                                        <button type="button" class="slot-btn" onclick="selectTime(this, '14:00:00')">02:00 PM</button>
                                        <button type="button" class="slot-btn" onclick="selectTime(this, '15:00:00')">03:00 PM</button>
                                        <button type="button" class="slot-btn" onclick="selectTime(this, '16:00:00')">04:00 PM</button>
                                    </div>
                                </div>

                                <button type="submit" class="btn btn-primary" style="width: 100%; padding: 15px; font-size: 1.1rem; border-radius: 12px; margin-top: 15px; box-shadow: 0 8px 20px rgba(0, 123, 255, 0.3);" id="btnBook">
                                    <i class="fas fa-check-circle" style="margin-right: 8px;"></i> Confirm Booking
                                </button>
                            </form>
                        </div>
                    </div>
                </div>

            </div>
        </main>
    </div>

    <script src="js/app.js"></script>
    <script>
        // Set today's date automatically
        document.getElementById('bookingDate').valueAsDate = new Date();

        // Time slot selection logic
        function selectTime(element, timeStr) {
            document.querySelectorAll('.slot-btn').forEach(el => el.classList.remove('selected'));
            element.classList.add('selected');
            document.getElementById('selectedTime').value = timeStr;
        }

        // Form submission animation
        document.getElementById('bookingForm').addEventListener('submit', function(e) {
            if(!document.getElementById('selectedTime').value) {
                e.preventDefault();
                showToast("Please select a time slot", "danger");
                return;
            }
            
            const btn = document.getElementById('btnBook');
            btn.innerHTML = '<i class="fas fa-spinner fa-spin"></i> Processing...';
        });
    </script>
</body>
</html>
