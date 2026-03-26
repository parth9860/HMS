<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Secure Password Reset | MediCore HMS</title>
    
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="css/style.css">
    
    <style>
        body { 
            margin: 0; padding: 0; min-height: 100vh; display: flex; align-items: center; 
            justify-content: center; font-family: 'Inter', sans-serif; background: #f1f5f9; 
        }
        
        .reset-container {
            width: 100%; max-width: 480px; background: white; padding: 2.5rem; 
            border-radius: 16px; box-shadow: 0 10px 25px rgba(0,0,0,0.05);
            position: relative; overflow: hidden;
        }

        .step-container {
            transition: all 0.4s cubic-bezier(0.4, 0, 0.2, 1);
            position: relative;
        }

        .hidden-step {
            display: none;
            opacity: 0;
            transform: translateX(100px);
        }

        .active-step {
            display: block;
            opacity: 1;
            transform: translateX(0);
            animation: slideIn 0.5s forwards;
        }

        @keyframes slideIn {
            from { opacity: 0; transform: translateX(30px); }
            to { opacity: 1; transform: translateX(0); }
        }

        .shake {
            animation: shake 0.5s cubic-bezier(.36,.07,.19,.97) both;
        }

        @keyframes shake {
            10%, 90% { transform: translate3d(-1px, 0, 0); }
            20%, 80% { transform: translate3d(2px, 0, 0); }
            30%, 50%, 70% { transform: translate3d(-4px, 0, 0); }
            40%, 60% { transform: translate3d(4px, 0, 0); }
        }

        .otp-inputs { display: flex; gap: 10px; justify-content: center; margin: 20px 0; }
        .otp-inputs input {
            width: 50px; height: 60px; font-size: 1.5rem; text-align: center;
            border: 2px solid #cbd5e1; border-radius: 8px; outline: none; transition: 0.3s;
        }
        .otp-inputs input:focus { border-color: var(--primary); box-shadow: 0 0 0 3px rgba(59, 130, 246, 0.2); }

        .loader {
            border: 3px solid #f3f3f3; 
            border-top: 3px solid var(--primary); 
            border-radius: 50%; width: 20px; height: 20px;
            animation: spin 1s linear infinite; display: inline-block; margin-right: 10px;
        }
        @keyframes spin { 0% { transform: rotate(0deg); } 100% { transform: rotate(360deg); } }

        .alert-error {
            background: #fef2f2; color: #b91c1c; padding: 12px; border-left: 4px solid #ef4444; 
            margin-bottom: 20px; border-radius: 4px; font-size: 0.9rem; display: none;
        }
        .alert-success {
            background: #f0fdf4; color: #166534; padding: 12px; border-left: 4px solid #22c55e; 
            margin-bottom: 20px; border-radius: 4px; font-size: 0.9rem; display: none;
        }
    </style>
</head>
<body>

    <div class="reset-container" id="mainContainer">
        
        <!-- ==================== STEP 1: REQUEST OTP ==================== -->
        <div id="step1" class="step-container active-step">
            <div style="text-align: center; margin-bottom: 2rem;">
                <div style="background: #eff6ff; width: 70px; height: 70px; border-radius: 50%; display: flex; align-items: center; justify-content: center; margin: 0 auto 15px;">
                    <i class="fas fa-shield-alt" style="font-size: 2.2rem; color: var(--primary);"></i>
                </div>
                <h2 style="font-size: 1.8rem; font-weight: 700; color: #0f172a;">Secure Reset</h2>
                <p style="color: #64748b; font-size: 0.95rem;">Enter details to receive a 6-digit OTP</p>
            </div>
            
            <div id="error1" class="alert-error"><i class="fas fa-exclamation-circle"></i> <span></span></div>

            <form id="formStep1" onsubmit="handleSendOTP(event)">
                <div class="form-group">
                    <label class="form-label">Account Role</label>
                    <select id="role" name="role" class="form-control" style="appearance:auto;" required>
                        <option value="ADMIN">Admin</option>
                        <option value="DOCTOR">Doctor</option>
                        <option value="PATIENT">Patient</option>
                    </select>
                </div>

                <div class="form-group">
                    <label class="form-label">Username</label>
                    <input type="text" id="username" name="username" class="form-control" placeholder="Enter username" required>
                </div>

                <div class="form-group">
                    <label class="form-label">Registered Email / Mobile</label>
                    <input type="text" id="contact" name="contact" class="form-control" placeholder="Enter email or mobile" required>
                </div>

                <button type="submit" id="btnSendOTP" class="btn btn-primary" style="width: 100%; height: 50px; font-weight: 600; margin-top: 15px;">
                    <span id="btnText1">Send Secure OTP</span>
                </button>
            </form>
            <div style="text-align: center; margin-top: 25px;">
                <a href="index.html" style="font-weight: 500; color: #64748b; text-decoration: none;"><i class="fas fa-arrow-left"></i> Back to Login</a>
            </div>
        </div>


        <!-- ==================== STEP 2: VERIFY OTP ==================== -->
        <div id="step2" class="step-container hidden-step">
            <div style="text-align: center; margin-bottom: 1.5rem;">
                <h2 style="font-size: 1.8rem; font-weight: 700; color: #0f172a;">Verify OTP</h2>
                <p style="color: #64748b; font-size: 0.95rem;">We sent a 6-digit code to your contact.</p>
                <h3 id="timerDisplay" style="color: var(--primary); font-weight: 700; margin-top: 10px;">05:00</h3>
            </div>
            
            <div id="error2" class="alert-error"><i class="fas fa-exclamation-circle"></i> <span></span></div>

            <form id="formStep2" onsubmit="handleVerifyOTP(event)">
                <div class="otp-inputs">
                    <input type="text" maxlength="1" class="otp-box" required>
                    <input type="text" maxlength="1" class="otp-box" required>
                    <input type="text" maxlength="1" class="otp-box" required>
                    <input type="text" maxlength="1" class="otp-box" required>
                    <input type="text" maxlength="1" class="otp-box" required>
                    <input type="text" maxlength="1" class="otp-box" required>
                </div>
                <!-- Hidden combined OTP -->
                <input type="hidden" id="fullOtp" name="fullOtp">

                <button type="submit" id="btnVerifyOTP" class="btn btn-primary" style="width: 100%; height: 50px; font-weight: 600; margin-top: 15px;">
                    <span id="btnText2">Verify Code</span>
                </button>
            </form>
            <div style="text-align: center; margin-top: 20px;">
                <span style="color: #64748b;">Didn't receive code? </span>
                <a href="#" id="resendLink" style="font-weight: 600; color: #94a3b8; pointer-events: none;">Resend OTP</a>
            </div>
        </div>


        <!-- ==================== STEP 3: RESET PASSWORD ==================== -->
        <div id="step3" class="step-container hidden-step">
            <div style="text-align: center; margin-bottom: 2rem;">
                <div style="background: #f0fdf4; width: 70px; height: 70px; border-radius: 50%; display: flex; align-items: center; justify-content: center; margin: 0 auto 15px;">
                    <i class="fas fa-check" style="font-size: 2.2rem; color: #16a34a;"></i>
                </div>
                <h2 style="font-size: 1.8rem; font-weight: 700; color: #0f172a;">Create New Password</h2>
                <p style="color: #64748b; font-size: 0.95rem;">Please enter a strong new password</p>
            </div>
            
            <div id="error3" class="alert-error"><i class="fas fa-exclamation-circle"></i> <span></span></div>
            <div id="success3" class="alert-success"><i class="fas fa-check-circle"></i> <span></span></div>

            <form id="formStep3" onsubmit="handleResetPassword(event)">
                <div class="form-group">
                    <label class="form-label">New Password</label>
                    <input type="password" id="newPassword" class="form-control" placeholder="Enter new password" required autocomplete="new-password">
                </div>

                <div class="form-group">
                    <label class="form-label">Confirm Password</label>
                    <input type="password" id="confirmPassword" class="form-control" placeholder="Confirm new password" required autocomplete="new-password">
                </div>

                <button type="submit" id="btnResetPassword" class="btn btn-primary" style="width: 100%; height: 50px; font-weight: 600; margin-top: 10px;">
                    <span id="btnText3">Update Password</span>
                </button>
            </form>
        </div>

    </div>

    <!-- JavaScript Logic for Steps & Animation -->
    <script>
        // DOM Elements
        const step1 = document.getElementById('step1');
        const step2 = document.getElementById('step2');
        const step3 = document.getElementById('step3');
        const mainContainer = document.getElementById('mainContainer');

        let countdownInterval;

        // OTP Input Auto-Tab Logic
        const otpBoxes = document.querySelectorAll('.otp-box');
        otpBoxes.forEach((box, i) => {
            box.addEventListener('keyup', (e) => {
                if(e.key >= 0 && e.key <= 9) {
                    if(i < otpBoxes.length - 1) {
                        otpBoxes[i+1].focus();
                    }
                } else if(e.key === 'Backspace') {
                    if(i > 0) otpBoxes[i-1].focus();
                }
            });
        });

        // Start Timer
        function startTimer(duration) {
            let timer = duration, minutes, seconds;
            const display = document.getElementById('timerDisplay');
            const resendLink = document.getElementById('resendLink');
            
            resendLink.style.pointerEvents = 'none';
            resendLink.style.color = '#94a3b8';

            clearInterval(countdownInterval);
            countdownInterval = setInterval(function () {
                minutes = parseInt(timer / 60, 10);
                seconds = parseInt(timer % 60, 10);
                minutes = minutes < 10 ? "0" + minutes : minutes;
                seconds = seconds < 10 ? "0" + seconds : seconds;
                display.textContent = minutes + ":" + seconds;

                if (--timer < 0) {
                    clearInterval(countdownInterval);
                    display.textContent = "EXPIRED";
                    resendLink.style.pointerEvents = 'auto';
                    resendLink.style.color = 'var(--primary)';
                }
            }, 1000);
        }

        // Show Error & Shake
        function showError(stepId, msg) {
            const errDiv = document.getElementById('error' + stepId);
            errDiv.querySelector('span').textContent = msg;
            errDiv.style.display = 'block';
            mainContainer.classList.remove('shake');
            void mainContainer.offsetWidth; // Trigger reflow
            mainContainer.classList.add('shake');
        }

        function hideError(stepId) {
            document.getElementById('error' + stepId).style.display = 'none';
        }

        // Handle Send OTP (Step 1 -> 2)
        async function handleSendOTP(e) {
            e.preventDefault();
            hideError('1');
            const role = document.getElementById('role').value;
            const username = document.getElementById('username').value;
            const contact = document.getElementById('contact').value;
            
            const btn = document.getElementById('btnSendOTP');
            const btnText = document.getElementById('btnText1');
            
            btnText.innerHTML = '<span class="loader"></span> Sending...';
            btn.disabled = true;

            try {
                // We use URL params via POST just to make it easy for the servlet
                const params = new URLSearchParams();
                params.append('action', 'sendOTP');
                params.append('role', role);
                params.append('username', username);
                params.append('contact', contact);

                const response = await fetch('ForgotPasswordServlet', {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
                    body: params.toString()
                });
                
                const result = await response.json();
                
                if(result.success) {
                    step1.classList.remove('active-step');
                    step1.classList.add('hidden-step');
                    setTimeout(() => {
                        step2.classList.remove('hidden-step');
                        step2.classList.add('active-step');
                        otpBoxes[0].focus();
                        startTimer(300); // 5 mins
                    }, 400);
                } else {
                    showError('1', result.message || 'Invalid username or contact.');
                }
            } catch (err) {
                showError('1', 'Server error. Please try again.');
            } finally {
                btnText.innerHTML = 'Send Secure OTP';
                btn.disabled = false;
            }
        }

        // Handle Verify OTP (Step 2 -> 3)
        async function handleVerifyOTP(e) {
            e.preventDefault();
            hideError('2');
            
            let otp = '';
            otpBoxes.forEach(b => otp += b.value);
            if(otp.length < 6) {
                showError('2', 'Please enter a valid 6-digit OTP.');
                return;
            }

            const username = document.getElementById('username').value;
            
            const btn = document.getElementById('btnVerifyOTP');
            const btnText = document.getElementById('btnText2');
            
            btnText.innerHTML = '<span class="loader"></span> Verifying...';
            btn.disabled = true;

            try {
                const params = new URLSearchParams();
                params.append('action', 'verifyOTP');
                params.append('username', username);
                params.append('otp', otp);

                const response = await fetch('ForgotPasswordServlet', {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
                    body: params.toString()
                });
                
                const result = await response.json();
                
                if(result.success) {
                    step2.classList.remove('active-step');
                    step2.classList.add('hidden-step');
                    clearInterval(countdownInterval);
                    setTimeout(() => {
                        step3.classList.remove('hidden-step');
                        step3.classList.add('active-step');
                        document.getElementById('newPassword').focus();
                    }, 400);
                } else {
                    showError('2', result.message || 'Incorrect or Expired OTP.');
                }
            } catch (err) {
                showError('2', 'Server verification error.');
            } finally {
                btnText.innerHTML = 'Verify Code';
                btn.disabled = false;
            }
        }

        // Handle Reset Password (Step 3 -> Finish)
        async function handleResetPassword(e) {
            e.preventDefault();
            hideError('3');
            
            const newPass = document.getElementById('newPassword').value;
            const confPass = document.getElementById('confirmPassword').value;
            
            if(newPass.length < 6) {
                showError('3', 'Password must be at least 6 characters.');
                return;
            }
            if(newPass !== confPass) {
                showError('3', 'Passwords do not match.');
                return;
            }

            const role = document.getElementById('role').value;
            const username = document.getElementById('username').value;

            const btn = document.getElementById('btnResetPassword');
            const btnText = document.getElementById('btnText3');
            
            btnText.innerHTML = '<span class="loader"></span> Updating...';
            btn.disabled = true;

            try {
                const params = new URLSearchParams();
                params.append('action', 'resetPassword');
                params.append('role', role);
                params.append('username', username);
                params.append('newPassword', newPass);

                const response = await fetch('ForgotPasswordServlet', {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
                    body: params.toString()
                });
                
                const result = await response.json();
                
                if(result.success) {
                    const succDiv = document.getElementById('success3');
                    succDiv.querySelector('span').textContent = 'Password reset securely! Redirecting...';
                    succDiv.style.display = 'block';
                    
                    setTimeout(() => {
                        window.location.href = 'index.html?pass_reset=1';
                    }, 2000);
                } else {
                    showError('3', result.message || 'Failed to securely reset password.');
                    btnText.innerHTML = 'Update Password';
                    btn.disabled = false;
                }
            } catch (err) {
                showError('3', 'Server connection error.');
                btnText.innerHTML = 'Update Password';
                btn.disabled = false;
            }
        }
    </script>

</body>
</html>
