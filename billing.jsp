<%@ page import="java.sql.*, utils.DBConnection" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>HMS | Billing & Invoicing</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="css/style.css">
    <style>
        .billing-layout {
            display: grid;
            grid-template-columns: 1fr 2fr;
            gap: 25px;
        }

        .invoice-paper {
            background: #fff;
            padding: 40px;
            border-radius: var(--border-radius);
            box-shadow: 0 10px 40px rgba(0,0,0,0.08);
            position: relative;
        }

        /* Watermark */
        .invoice-paper::before {
            content: '\f0f1';
            font-family: 'Font Awesome 5 Free';
            font-weight: 900;
            position: absolute;
            top: 50%;
            left: 50%;
            transform: translate(-50%, -50%);
            font-size: 15rem;
            color: rgba(0, 123, 255, 0.03);
            z-index: 0;
            pointer-events: none;
        }

        .invoice-header {
            display: flex;
            justify-content: space-between;
            border-bottom: 2px solid var(--primary);
            padding-bottom: 20px;
            margin-bottom: 30px;
            position: relative;
            z-index: 1;
        }

        .invoice-details {
            display: flex;
            justify-content: space-between;
            margin-bottom: 30px;
            position: relative;
            z-index: 1;
        }

        .invoice-table {
            width: 100%;
            border-collapse: collapse;
            margin-bottom: 30px;
            position: relative;
            z-index: 1;
        }

        .invoice-table th, .invoice-table td {
            padding: 12px;
            border-bottom: 1px solid var(--border);
            text-align: left;
        }

        .invoice-table th {
            background: rgba(0, 123, 255, 0.05);
            color: var(--primary-dark);
        }

        .invoice-total {
            width: 300px;
            margin-left: auto;
            position: relative;
            z-index: 1;
        }

        .invoice-total-row {
            display: flex;
            justify-content: space-between;
            padding: 8px 0;
        }

        .invoice-total-row.grand-total {
            font-size: 1.2rem;
            font-weight: 700;
            color: var(--primary);
            border-top: 2px solid var(--border);
            padding-top: 15px;
            margin-top: 10px;
        }

        .status-stamp {
            position: absolute;
            top: 40px;
            right: 40px;
            font-size: 2rem;
            font-weight: 800;
            text-transform: uppercase;
            border: 4px solid;
            padding: 5px 15px;
            transform: rotate(-15deg);
            opacity: 0.8;
            pointer-events: none;
        }
        
        .stamp-paid { color: var(--success); border-color: var(--success); }
        .stamp-unpaid { color: var(--danger); border-color: var(--danger); }

        @media (max-width: 992px) {
            .billing-layout {
                grid-template-columns: 1fr;
            }
        }
    </style>
</head>
<body>

    <div class="app-container">
        <!-- Sidebar -->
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
                <li class="menu-item"><a href="appointments.jsp" class="menu-link"><i class="fas fa-calendar-check"></i> <span>Appointments</span></a></li>
                <li class="menu-item"><a href="billing.jsp" class="menu-link active"><i class="fas fa-file-invoice-dollar"></i> <span>Billing</span></a></li>
            </ul>
        </aside>

        <!-- Main Content -->
        <main class="main-content">
            <header class="top-header">
                <div class="header-left">
                    <button id="sidebarToggle" class="btn btn-outline" style="border:none; font-size: 1.2rem;">
                        <i class="fas fa-bars"></i>
                    </button>
                    <h2 style="margin:0; margin-left:15px; font-size: 1.4rem;">Financials & Billing</h2>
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
                
                <div class="billing-layout stagger-container">
                    
                    <!-- Left: Invoice Generator/List -->
                    <div class="glass-panel animate-slide-up" style="animation-delay: 0.1s;">
                        <h3 style="margin-top:0; color:var(--primary);"><i class="fas fa-file-invoice"></i> Generate Invoice</h3>
                        
                        <form id="invoiceForm">
                            <div class="form-group">
                                <label class="form-label">Select Appointment</label>
                                <select class="form-control" id="aptSelect">
                                    <option value="">-- Pending Appointments --</option>
                                    <%
                                        Connection connBill = null;
                                        Statement stBill = null;
                                        ResultSet rsb = null;
                                        try {
                                            connBill = DBConnection.getConnection();
                                            stBill = connBill.createStatement();
                                            // Fetch completed or pending appointments that are not fully billed yet
                                            String aptSql = "SELECT a.appointment_id, p.full_name, d.specialization FROM appointment a " +
                                                            "JOIN patient p ON a.patient_id = p.patient_id " +
                                                            "JOIN doctor d ON a.doctor_id = d.doctor_id " +
                                                            "ORDER BY a.appointment_date DESC";
                                            rsb = stBill.executeQuery(aptSql);
                                            while(rsb.next()) {
                                    %>
                                    <option value="<%= rsb.getInt("appointment_id") %>"><%= rsb.getString("full_name") %> - <%= rsb.getString("specialization") %> (#A<%= rsb.getInt("appointment_id") %>)</option>
                                    <%      } 
                                        } catch(Exception e) { e.printStackTrace(); } 
                                        finally { if(rsb!=null)rsb.close(); if(stBill!=null)stBill.close(); /* Keep conn open for invoices */ }
                                    %>
                                </select>
                            </div>

                            <div class="form-group">
                                <label class="form-label">Add Additional Charges</label>
                                <div style="display:flex; gap:10px; margin-bottom:10px;">
                                    <input type="text" id="descInput" class="form-control" placeholder="Description (e.g. Blood Test)">
                                    <input type="number" id="amtInput" class="form-control" placeholder="Amount ($)" style="width: 120px;">
                                    <button type="button" class="btn btn-outline" onclick="addCharge()"><i class="fas fa-plus"></i></button>
                                </div>
                            </div>

                            <button type="button" class="btn btn-primary" style="width:100%;" onclick="generateInvoice()">Update Preview</button>
                        </form>

                        <hr style="border:0; border-top:1px solid var(--border); margin: 20px 0;">

                        <h4 style="margin-bottom: 15px;">Recent Invoices</h4>
                        <ul style="list-style:none; padding:0; margin:0; display:flex; flex-direction:column; gap:10px;">
                            <%
                                Statement stInv = null;
                                ResultSet rsInv = null;
                                try {
                                    stInv = connBill.createStatement();
                                    String invSql = "SELECT b.bill_id, b.total_amount, b.status, p.full_name " +
                                                    "FROM bill b JOIN patient p ON b.patient_id = p.patient_id " +
                                                    "ORDER BY b.bill_id DESC LIMIT 5";
                                    rsInv = stInv.executeQuery(invSql);
                                    while(rsInv.next()) {
                                        String stat = rsInv.getString("status");
                                        String badge = "PAID".equalsIgnoreCase(stat) ? "badge-success" : "badge-warning";
                            %>
                            <li style="display:flex; justify-content:space-between; align-items:center; padding:12px; background:rgba(0,0,0,0.02); border-radius:6px;">
                                <div>
                                    <p style="margin:0; font-weight:600; font-size:0.95rem;">INV-2026-<%= String.format("%03d", rsInv.getInt("bill_id")) %></p>
                                    <p style="margin:0; font-size:0.8rem; color:var(--text-muted);"><%= rsInv.getString("full_name") %></p>
                                </div>
                                <div style="text-align:right;">
                                    <p style="margin:0; font-weight:600;">$<%= rsInv.getDouble("total_amount") %></p>
                                    <span class="badge <%= badge %>" style="font-size:0.65rem;"><%= stat %></span>
                                </div>
                            </li>
                            <%      } 
                                } catch(Exception e) { e.printStackTrace(); } 
                                finally { if(rsInv!=null)rsInv.close(); if(stInv!=null)stInv.close(); if(connBill!=null)connBill.close(); }
                            %>
                        </ul>
                    </div>

                    <!-- Right: Live Invoice Preview -->
                    <div class="invoice-paper animate-slide-up" style="animation-delay: 0.2s;" id="invoicePreview">
                        <div class="status-stamp stamp-unpaid" id="stamp">UNPAID</div>
                        
                        <div class="invoice-header">
                            <div>
                                <h2 style="color:var(--primary); margin:0; font-size:2rem;"><i class="fas fa-hospital"></i> MediCore HMS</h2>
                                <p style="color:var(--text-muted); margin:5px 0 0 0;">123 Healthcare Ave, NY 10001<br>contact@medicore.local | +1 800 555 1234</p>
                            </div>
                            <div style="text-align:right;">
                                <h1 style="color:#2c3e50; margin:0; text-transform:uppercase; letter-spacing:2px;">Invoice</h1>
                                <p style="margin:5px 0 0 0; font-weight:600;">#<span id="invNumber">INV-2026-042</span></p>
                                <p style="margin:0; color:var(--text-muted);">Date: <span id="invDate">Mar 22, 2026</span></p>
                            </div>
                        </div>

                        <div class="invoice-details">
                            <div>
                                <p style="color:var(--text-muted); font-size:0.85rem; text-transform:uppercase; margin:0 0 5px 0;">Patient Information</p>
                                <h4 style="margin:0 0 5px 0;" id="patName">John Doe</h4>
                                <p style="margin:0; color:var(--text-muted); font-size:0.9rem;">ID: #P001<br>johndoe@example.com</p>
                            </div>
                            <div style="text-align:right;">
                                <p style="color:var(--text-muted); font-size:0.85rem; text-transform:uppercase; margin:0 0 5px 0;">Attending Doctor</p>
                                <h4 style="margin:0 0 5px 0;" id="docName">Dr. John Smith</h4>
                                <p style="margin:0; color:var(--text-muted); font-size:0.9rem;">Cardiology Dept.</p>
                            </div>
                        </div>

                        <table class="invoice-table">
                            <thead>
                                <tr>
                                    <th style="width: 50%;">Description</th>
                                    <th style="text-align:center;">Qty</th>
                                    <th style="text-align:right;">Unit Price ($)</th>
                                    <th style="text-align:right;">Total ($)</th>
                                </tr>
                            </thead>
                            <tbody id="invoiceItems">
                                <tr>
                                    <td>Cardiology Consultation Fee</td>
                                    <td style="text-align:center;">1</td>
                                    <td style="text-align:right;">800.00</td>
                                    <td style="text-align:right;">800.00</td>
                                </tr>
                            </tbody>
                        </table>

                        <div class="invoice-total">
                            <div class="invoice-total-row">
                                <span style="color:var(--text-muted);">Subtotal:</span>
                                <span id="subTotal">$800.00</span>
                            </div>
                            <div class="invoice-total-row">
                                <span style="color:var(--text-muted);">Tax (5%):</span>
                                <span id="taxAmt">$40.00</span>
                            </div>
                            <div class="invoice-total-row grand-total">
                                <span>Total Amount:</span>
                                <span id="grandTotal">$840.00</span>
                            </div>
                        </div>

                        <div style="margin-top: 50px; display:flex; gap:15px; position:relative; z-index:1;">
                            <button class="btn btn-secondary" onclick="processPayment()"><i class="fas fa-credit-card"></i> Process Payment</button>
                            <button class="btn btn-outline" onclick="window.print()"><i class="fas fa-print"></i> Print</button>
                            <button class="btn btn-primary" onclick="generatePdf()"><i class="fas fa-file-pdf"></i> Download</button>
                        </div>
                    </div>

                </div>

            </div>
        </main>
    </div>

    <script src="js/app.js"></script>
    <script>
        let items = [
            { desc: 'Cardiology Consultation Fee', qty: 1, price: 800.00 }
        ];

        function addCharge() {
            const desc = document.getElementById('descInput').value;
            const amt = parseFloat(document.getElementById('amtInput').value);
            
            if(desc && amt) {
                items.push({ desc: desc, qty: 1, price: amt });
                document.getElementById('descInput').value = '';
                document.getElementById('amtInput').value = '';
                renderInvoice();
                showToast("Charge added to invoice.");
            }
        }

        function renderInvoice() {
            const tbody = document.getElementById('invoiceItems');
            let html = '';
            let sub = 0;

            items.forEach(item => {
                const total = item.qty * item.price;
                sub += total;
                html += `
                    <tr class="animate-fade-in">
                        <td>${item.desc}</td>
                        <td style="text-align:center;">${item.qty}</td>
                        <td style="text-align:right;">${item.price.toFixed(2)}</td>
                        <td style="text-align:right;">${total.toFixed(2)}</td>
                    </tr>
                `;
            });

            tbody.innerHTML = html;
            
            const tax = sub * 0.05;
            const grand = sub + tax;
            
            // Animate number change
            document.getElementById('subTotal').innerText = `$${sub.toFixed(2)}`;
            document.getElementById('taxAmt').innerText = `$${tax.toFixed(2)}`;
            document.getElementById('grandTotal').innerText = `$${grand.toFixed(2)}`;
            
            // Pop effect on grand total
            const gt = document.getElementById('grandTotal');
            gt.style.animation = 'none';
            gt.offsetHeight; /* trigger reflow */
            gt.style.animation = 'pulse 0.5s';
        }

        function generateInvoice() {
            // In a real app, you'd fetch patient/doctor details via AJAX based on select box
            renderInvoice();
            showToast("Preview updated successfully.");
        }

        function processPayment() {
            const btn = document.querySelector('.btn-secondary');
            btn.innerHTML = '<i class="fas fa-circle-notch fa-spin"></i> Processing...';
            
            // Payment success animation
            setTimeout(() => {
                const stamp = document.getElementById('stamp');
                stamp.innerText = 'PAID';
                stamp.className = 'status-stamp stamp-paid';
                
                // Add pop animation to stamp
                stamp.style.transform = 'rotate(-15deg) scale(1.5)';
                setTimeout(() => {
                    stamp.style.transform = 'rotate(-15deg) scale(1)';
                    stamp.style.transition = 'transform 0.3s cubic-bezier(0.175, 0.885, 0.32, 1.275)';
                }, 50);

                showToast("Payment processed successfully!", "success");
                btn.innerHTML = '<i class="fas fa-check"></i> Paid';
                btn.disabled = true;
                
                // Here we would typically submit a form or AJAX request to BillingServlet
            }, 1500);
        }

        function generatePdf() {
            showToast("PDF Generation started...", "primary");
            // Integration with jsPDF can be done here
        }
    </script>
</body>
</html>
