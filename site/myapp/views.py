from django.shortcuts import render
from datetime import datetime
from django.contrib.auth import authenticate, login, update_session_auth_hash, logout
from django.views.decorators.csrf import csrf_exempt
from django.contrib import messages
from myapp.models import Worker, Usertable, Request, Review, Complaint, Chat, Chatbot, Bill, Feedback_table,PasswordResetOTP
from django.shortcuts import redirect
from django.contrib.auth.hashers import check_password
from django.http import JsonResponse
from django.contrib.auth.models import User, Group
from django.conf import settings

@csrf_exempt
def logins(request):
    return render(request,"Loginindex.html")

def login_post(request):
    username = request.POST["username"]
    password = request.POST["password"]


    user = authenticate(request, username=username, password=password)
    if user is not None:
        if user.groups.filter(name="Admin").exists():
            login(request, user)
            return redirect('/myapp/homepage/')
    else:
        messages.warning(request, "Invalid username or password")
        return redirect('/myapp/logins/')


def homepage(request):
    return render(request,"homeindex.html")


@csrf_exempt
def changepassword(request):
    if request.method == "POST":
        currentpasspwrd = request.POST["currentpassword"]
        newpassword = request.POST["newpassword"]

        print(request.user)
        f = check_password(currentpasspwrd, request.user.password)
        if f:
            user = request.user
            user.set_password(newpassword)
            user.save()

            logout(request)

            # update_session_auth_hash(request,userm)
            messages.success(request, 'Password changed successfully')
            return redirect('/myapp/logintem/')
        else:
            logout(request)
            messages.success(request, 'Password updated successfully. Please lgin try again')
            return redirect('/myapp/logintem/')

    return render(request, "change password.html")


def logouta(request):
    logout(request)
    return redirect('/myapp/logintem/')


def view_worker(request):
    a = Worker.objects.all()
    return render(request, "verify workers.html", {"data": a})


def accept_req(request, id):
    Worker.objects.filter(id=id).update(status="accepted")
    return redirect('/myapp/view_worker/')


def reject_req(request, id):
    Worker.objects.filter(id=id).update(status="rejected")
    return redirect('/myapp/view_worker/')


def view_complaint(request):
    a = Complaint.objects.all()
    return render(request, 'view complaint.html', {"data": a})


def view_user(request):
    a = Usertable.objects.all()
    return render(request, "view user.html", {"data": a})


def view_review(request):
    a = Review.objects.all()
    return render(request, 'view review.html', {"data": a})


# def view_feedback(request):
#     a=Feedback.objects.all()
#     return render(request,'view feedback.html',{"data":a})

def admin_send_reply(request, id):
    return render(request, 'send reply.html', {"id": id})


def admin_send_reply_post(request):
    reply = request.POST['textfield']
    id = request.POST['id']
    Complaint.objects.filter(id=id).update(reply=reply, status='Replied')
    return redirect('/myapp/view_complaint/')


def admin_view_feedback(request):
    a = Feedback_table.objects.all()
    return render(request, 'view feedback.html', {"data": a})


######################### WORKER ############################################

def and_login(request):
    username = request.POST['username']
    password = request.POST.get('password')
    if not username or not password:
        return JsonResponse({"status": "no"})
    user = authenticate(request, username=username, password=password)
    if user is not None:
        if user.groups.filter(name="Worker"):
            obx = Worker.objects.filter(user=user.id)
            if Worker.objects.filter(status="accepted").exists():
                return JsonResponse({"status": "ok", "lid": user.id, "type": "Worker"})
        elif user.groups.filter(name="User"):
            wid = Usertable.objects.get(user=user.id).id
            return JsonResponse({"status": "ok", "lid": user.id, "type": "User"})
        else:
            return JsonResponse({"status": "no"})
    return JsonResponse({"status": "no"})


def Worker_signup(request):
    name = request.POST['name']
    email = request.POST['email']
    place = request.POST['place']
    district = request.POST['district']
    pincode = request.POST['pincode']
    phone = request.POST['phone']
    dob = request.POST['dob']
    photo = request.FILES['photo']
    proof = request.FILES['proof']
    gender = request.POST['gender']
    username = request.POST['username']
    password = request.POST['password']

    user = User.objects.create_user(username=username, password=password)
    user.save()
    user.groups.add(Group.objects.get(name="Worker"))

    a = Worker()
    a.name = name
    a.email = email
    a.place = place
    a.district = district
    a.status = "pending"
    a.pincode = pincode
    a.phone = phone
    a.dob = dob
    a.phone = phone
    a.dob = dob
    a.gender = gender
    a.photo = photo
    a.proof = proof
    a.user = user
    a.latitude = '0'
    a.longitude = '0'

    a.save()
    return JsonResponse({"status": "ok"})


def Viewprofile(request):
    lid = request.POST['lid']
    a = Worker.objects.get(user=lid)

    return JsonResponse({
        "status": "ok",
        "id": str(a.id),
        "name": a.name,
        "place": a.place,
        "district": a.district,
        "pin": a.pincode,
        "phone": a.phone,
        "email": a.email,
        "dob": str(a.dob),
        "gender": a.gender,
        "photo": str(a.photo.url),
    })


def Edit_profile(request):
    lid = request.POST['lid']
    name = request.POST['name']
    email = request.POST['email']
    place = request.POST['place']
    district = request.POST['district']
    pincode = request.POST['pincode']
    phone = request.POST['phone']
    dob = request.POST['dob']
    gender = request.POST['gender']

    b = Worker.objects.get(user_id=lid)

    b.name = name
    b.email = email
    b.place = place
    b.district = district
    b.pincode = pincode
    b.phone = b.phone
    b.dob = dob
    b.phone = phone
    b.gender = gender
    if 'photo' in request.FILES:
        b.photo = request.FILES['photo']
    b.save()
    return JsonResponse({"status": "ok"})


def change_pssword_flut(request):
    lid=request.POST['lid']
    currpassword = request.POST['currpassword']
    newpassword = request.POST['newpassword']
    conpassword = request.POST['conpassword']

    check = User.objects.filter(id=lid, password=currpassword)
    if check.exists():
        get = User.objects.get(id=lid, password=currpassword)
        if newpassword == conpassword:
            User.objects.filter(id=lid).update(password=conpassword)
            return JsonResponse({"status": "ok"})
        else:
            return JsonResponse({"status": "no"})
    else:
        return JsonResponse({"status": "no"})


def view_user_request(request):
    if request.method == "POST":
        lid = request.POST.get('lid')
        if not lid:
            return JsonResponse({"status": "error", "message": "Login ID missing"}, status=400)

        # Fetch requests for worker corresponding to login ID
        data = Request.objects.filter(WORKER__user_id=lid)
        l = []

        for i in data:
            l.append({
                "id": i.id,
                "login_id": i.USER.user.id,
                "User": i.USER.name,
                "date": str(i.date),
                "status": i.Status
            })
        print(l)

        return JsonResponse({"status": "ok", "data": l})

    return JsonResponse({"status": "error", "message": "Invalid method"}, status=405)


def accept_request(request):
    rid = request.POST['rid']
    Request.objects.filter(id=rid).update(Status="Accepted")

    return JsonResponse({"status": "ok"})


def reject_request(request):
    rid = request.POST['rid']
    Request.objects.filter(id=rid).update(Status="Rejected")
    return JsonResponse({"status": "ok"})


def view_payment_status(request):
    return JsonResponse({"status": "ok"})


##################### USER ##########################

def user_signup(request):
    name = request.POST['name']
    email = request.POST['email']
    place = request.POST['place']
    district = request.POST['district']
    pincode = request.POST['pincode']
    phone = request.POST['phone']
    photo = request.FILES['photo']

    username = request.POST['username']
    password = request.POST['password']

    obj = User.objects.all()
    l = []
    for i in obj:
        l.append(i.email)
    if email in l:
        print("emailllllllllllllllll")
        return JsonResponse({"status": "not"})
    else:
        user = User.objects.create_user(username=username, password=password, email=email, first_name=name)
        user.save()
        user.groups.add(Group.objects.get(name="User"))

        a = Usertable()
        a.name = name
        a.email = email
        a.place = place
        a.district = district
        a.photo = photo
        a.pincode = pincode
        a.phone = phone
        a.photo = photo
        a.latitude = '0'
        a.longitude = '0'
        a.user = user
        a.save()
        print("okkkkkkkkkkkkkkkkkkkkkkkkk")
        return JsonResponse({"status": "ok"})


# def haversine(lat1, lon1, lat2, lon2):
#     lat1, lon1, lat2, lon2 = map(math.radians, [lat1, lon1, lat2, lon2])
#
#     dlat = lat2 - lat1
#     dlon = lon2 - lon1
#
#     a = math.sin(dlat/2)**2 + \
#         math.cos(lat1) * math.cos(lat2) * math.sin(dlon/2)**2
#
#     c = 2 * math.asin(math.sqrt(a))
#
#     return 6371 * c   # distance in KM
#
#

@csrf_exempt
def fetch_current_location(request):
    if request.method == "POST":
        lid = request.POST.get("lid")
        latitude = request.POST.get("latitude")
        longitude = request.POST.get("longitude")

        try:
            user = Usertable.objects.get(user_id=lid)
            user.latitude = latitude
            user.longitude = longitude
            user.save()

            return JsonResponse({
                "status": "ok",
                "message": "Location updated successfully",
                "latitude": latitude,
                "longitude": longitude
            })

        except Usertable.DoesNotExist:
            return JsonResponse({"status": "error", "message": "Invalid User ID"})

    return JsonResponse({"status": "error", "message": "POST request required"})


@csrf_exempt
def fetch_current_location_worker(request):
    if request.method == "POST":
        lid = request.POST.get("lid")
        latitude = request.POST.get("latitude")
        longitude = request.POST.get("longitude")

        try:
            user = Worker.objects.get(user_id=lid)
            user.latitude = latitude
            user.longitude = longitude
            user.save()

            return JsonResponse({
                "status": "ok",
                "message": "Location updated successfully",
                "latitude": latitude,
                "longitude": longitude
            })

        except Usertable.DoesNotExist:
            return JsonResponse({"status": "error", "message": "Invalid User ID"})

    return JsonResponse({"status": "error", "message": "POST request required"})


def User_viewprofile(request):
    lid = request.POST['lid']
    a = Usertable.objects.get(user=lid)

    return JsonResponse({"status": "ok",
                         "name": a.name,
                         "email": a.email,
                         "place": a.place,
                         "district": a.district,
                         "photo": str(a.photo.url),
                         "pincode": a.pincode,
                         "phone": a.phone,
                         })


def user_Edit_profile(request):
    name = request.POST['name']
    email = request.POST['email']
    place = request.POST['place']
    district = request.POST['district']
    pincode = request.POST['pincode']
    phone = request.POST['phone']

    b = Usertable.objects.get(user_id=lid)

    b.name = name
    b.email = email
    b.place = place
    b.district = district
    b.pincode = pincode
    b.phone = phone
    if 'photo' in request.FILES:
        b.photo = request.FILES['photo']
    b.save()
    return JsonResponse({"status": "ok"})


def user_sendcomplaint(request):
    complaint = request.POST['complaint']
    lid = request.POST['lid']

    try:
        # Get the Usertable object through the User relationship
        user_obj = Usertable.objects.get(user__id=lid)

        # Create complaint
        Complaint.objects.create(
            USER=user_obj,
            complaint=complaint,
            reply='pending',
            status='pending',
            date=datetime.datetime.now().date()
        )

        return JsonResponse({"status": "ok"})
    except Usertable.DoesNotExist:
        return JsonResponse({"status": "error", "message": "User not found"})
    except Exception as e:
        return JsonResponse({"status": "error", "message": str(e)})


def user_send_app_feedback(request):
    feedback = request.POST['complaint']
    lid = request.POST['lid']

    try:
        # Get the Usertable object through the User relationship
        user_obj = Usertable.objects.get(user__id=lid)

        # Create complaint
        Feedback_table.objects.create(
            USER=user_obj,
            feedback=feedback,

            date=datetime.datetime.now().date()
        )

        return JsonResponse({"status": "ok"})
    except Usertable.DoesNotExist:
        return JsonResponse({"status": "error", "message": "User not found"})
    except Exception as e:
        return JsonResponse({"status": "error", "message": str(e)})


def View_reply(request):
    lid = request.POST['lid']
    print(lid)
    a = Complaint.objects.filter(USER__user_id=lid)

    l = []
    for i in a:
        l.append({"id": i.id, "complaint": i.complaint, "reply": i.reply, "date": i.date})
    print(l)
    return JsonResponse({"status": "ok", "data": l})


def view_nearbyworker(request):
    a = Worker.objects.filter(status="accepted")
    l = []
    for i in a:
        l.append({"id": i.id, "name": i.name, "phone": i.phone, "place": i.place})
    return JsonResponse({"status": "ok", "data": l})


def view_request_status(request):
    lid = request.POST['lid']
    a = Request.objects.filter(USER__user_id=lid)
    l = []
    for i in a:
        l.append({
            "id": str(i.id),
            "LOGIN": str(i.WORKER.user.id),
            "date": str(i.date),
            "Status": i.Status, "worker": i.WORKER.name})
    print(l)
    return JsonResponse({"status": "ok", "data": l})


def view_bill(request):
    user_id = request.POST.get('id')  # login id
    if not user_id:
        return JsonResponse({"status": "error", "message": "User ID missing"})

    bills = Bill.objects.filter(REQUEST__USER__user_id=user_id)
    bill_list = []

    for bill in bills:
        bill_list.append({
            "id": bill.id,
            "amount": bill.amount,
            "status": bill.status
        })

    return JsonResponse({"status": "ok", "data": bill_list})


@csrf_exempt
def send_review(request):
    if request.method == "POST":
        userid = request.POST.get("userid")  # login id (User.id)
        workerid = request.POST.get("workerid")
        review_text = request.POST.get("review")
        rating = request.POST.get("rating")

        # Validation
        if not userid or not workerid or not review_text or not rating:
            return JsonResponse({
                "status": "error",
                "message": "Missing required fields"
            })

        try:
            # ✅ Correct foreign key lookup
            user = Usertable.objects.get(user__id=userid)
            worker = Worker.objects.get(id=workerid)

            # ✅ Save review
            Review.objects.create(
                USER=user,
                WORKER=worker,
                date=datetime.datetime.today().date(),
                review=review_text,
                rating=rating
            )

            return JsonResponse({"status": "ok"})

        except Usertable.DoesNotExist:
            return JsonResponse({"status": "error", "message": "User not found"})

        except Worker.DoesNotExist:
            return JsonResponse({"status": "error", "message": "Worker not found"})

        except Exception as e:
            return JsonResponse({"status": "error", "message": str(e)})

    return JsonResponse({"status": "invalid request"})


def send_request(request):
    lid = request.POST.get('lid')
    wid = request.POST.get('wid')

    print("LID:", lid)
    print("WID:", wid)

    if not lid or not wid:
        return JsonResponse({'status': 'failed', 'msg': 'Missing data'})

    req = Request.objects.filter(USER__user_id=lid, WORKER_id=wid).first()

    if req:
        return JsonResponse({'status': 'ok', 'req_status': req.Status})

    r = Request()
    r.USER = Usertable.objects.get(user=lid)
    r.WORKER_id = wid
    r.date = datetime.datetime.now().today()
    r.Status = "pending"
    r.save()

    return JsonResponse({'status': 'ok', 'req_status': r.Status})


# def send_request(request):
#     lid = request.POST.get('lid')
#     wid = request.POST.get('wid')
#
#     if not Usertable.objects.filter(user=lid).exists():
#         return JsonResponse({"status": "error", "message": "User does not exist"})
#
#     if not Worker.objects.filter(id=wid).exists():
#         return JsonResponse({"status": "error", "message": "Worker does not exist"})
#
#     user = Usertable.objects.get(user=lid)
#     worker = Worker.objects.get(id=wid)
#
#     if Request.objects.filter(USER=user, WORKER=worker, status='pending').exists():
#         return JsonResponse({"status": "error", "message": "You already have a pending request for this worker"})
#
#     a = Request()
#     a.USER = user
#     a.WORKER = worker
#     a.status = 'pending'
#     a.date = datetime.now()
#     a.save()
#
#     return JsonResponse({"status": "ok"})

def user_view_review(request):
    lid = request.POST['lid']
    a = Review.objects.filter(USER__user_id=lid)
    l = []
    for i in a:
        l.append({"id": i.id, "WORKER": i.WORKER.name, "date": i.date, "review": i.review, "rating": i.rating})
    return JsonResponse({"status": "ok", "data": l})


import json
import google.generativeai as genai
from django.http import JsonResponse
from django.views.decorators.csrf import csrf_exempt

# Configure Google Gemini API
import os
GOOGLE_API_KEY = os.environ.get("GOOGLE_API_KEY", "")
genai.configure(api_key=GOOGLE_API_KEY)

# Initialize Gemini Model
model = genai.GenerativeModel('gemini-2.5-flash')


@csrf_exempt
def chatbot_response(request):
    if request.method == 'POST':
        try:
            data = json.loads(request.body.decode('utf-8'))

            user_message = data.get('message', '').strip()
            lid = data.get('lid')

            if not user_message:
                return JsonResponse({'response': 'Please enter a valid question.'})

            if not lid:
                return JsonResponse({'response': 'User ID missing in request'}, status=400)

            usertable = Usertable.objects.get(user=lid)

            # AI response
            bot_response = model.generate_content(user_message).text.strip()

            # Save to DB
            Chatbot.objects.create(
                USER=usertable,
                date=datetime.datetime.now().today(),
                question=user_message,
                answer=bot_response
            )

            return JsonResponse({'response': bot_response})

        except Usertable.DoesNotExist:
            return JsonResponse({'response': 'User not found'}, status=404)

        except Exception as e:
            print(e)
            return JsonResponse({'response': str(e)}, status=500)

    return JsonResponse({'response': 'Invalid method'}, status=405)


@csrf_exempt
def chat_history(request):
    try:
        lid = request.GET.get('lid')

        if not lid:
            return JsonResponse({'response': 'User ID missing'}, status=400)

        usertable = Usertable.objects.get(user=lid)

        chats = Chatbot.objects.filter(USER=usertable).order_by('id')

        history = [{"question": c.question, "answer": c.answer} for c in chats]

        return JsonResponse(history, safe=False)

    except Usertable.DoesNotExist:
        return JsonResponse({'response': 'User not found'}, status=404)


def bill_entry(request):
    rid = request.POST.get('rid')
    amount = request.POST.get('amount')

    if not rid:
        return JsonResponse({"status": "error", "message": "Missing Request ID"})

    try:
        req = Request.objects.get(id=rid)

        # ✅ Check if a bill already exists for this request
        if Bill.objects.filter(REQUEST=req).exists():
            return JsonResponse({
                "status": "error",
                "message": "Bill already exists for this request"
            })

        # ✅ Create new bill
        a = Bill()
        a.REQUEST = req
        a.amount = amount
        a.status = "pending"
        a.save()

        return JsonResponse({"status": "ok"})

    except Request.DoesNotExist:
        return JsonResponse({"status": "error", "message": "Invalid Request ID"})


from django.utils import timezone
from django.http import JsonResponse


def User_sendchat(request):
    FROM_id = request.POST['from_id']
    TOID_id = request.POST['to_id']
    msg = request.POST['message']

    c = Chat()
    c.FROM_id = FROM_id
    c.TO_id = TOID_id
    c.message = msg
    c.time = datetime.datetime.now().strftime('%H:%M')
    c.date = timezone.now()  # ✅ timezone-aware UTC
    c.save()
    return JsonResponse({'status': "ok"})


def User_viewchat(request):
    from django.db.models import Q
    fromid = request.POST['from_id']
    toid = request.POST['to_id']

    res = Chat.objects.filter(
        Q(FROM_id=fromid, TO_id=toid) | Q(FROM_id=toid, TO_id=fromid)
    ).order_by('id')

    l = []
    for i in res:
        l.append({
            "id": i.id,
            "msg": i.message,
            "from": i.FROM_id,
            "to": i.TO_id,
            "date": i.date.isoformat(),  # ✅ send ISO string
            "time": i.time,  # ✅ send ISO string
        })

    return JsonResponse({"status": "ok", 'data': l})





def Worker_sendchat(request):
    FROM_id = request.POST['from_id']
    TOID_id = request.POST['to_id']
    msg = request.POST['message']

    c = Chat()
    c.FROM_id = FROM_id
    c.TO_id = TOID_id
    c.message = msg
    c.time = datetime.datetime.now().strftime('%H:%M')
    c.date = timezone.now()  # ✅ timezone-aware UTC
    c.save()
    return JsonResponse({'status': "ok"})


def Worker_viewchat(request):
    from django.db.models import Q
    fromid = request.POST['from_id']
    toid = request.POST['to_id']

    res = Chat.objects.filter(
        Q(FROM_id=fromid, TO_id=toid) | Q(FROM_id=toid, TO_id=fromid)
    ).order_by('id')

    l = []
    for i in res:
        l.append({
            "id": i.id,
            "msg": i.message,
            "from": i.FROM_id,
            "to": i.TO_id,
            "date": i.date.isoformat(),  # ✅ send ISO string
            "time": i.time,  # ✅ send ISO string
        })

    return JsonResponse({"status": "ok", 'data': l})


@csrf_exempt
def pay_bill(request):
    bill_id = request.POST.get('bill_id')
    user_id = request.POST.get('user_id')
    payment_method = request.POST.get('payment_method', 'Cash')
    amount = request.POST.get('amount')

    if not bill_id or not user_id:
        return JsonResponse({
            "status": "error",
            "message": "Missing required fields"
        })

    try:
        bill = Bill.objects.get(
            id=bill_id,
            REQUEST__USER__user_id=user_id
        )

        if bill.status.lower() == 'paid':
            return JsonResponse({
                "status": "error",
                "message": "Bill already paid"
            })

        bill.status = 'paid'
        bill.payment_method = payment_method
        bill.payment_date = datetime.datetime.now()
        bill.save()

        return JsonResponse({
            "status": "ok",
            "message": "Payment successful",
            "data": {
                "bill_id": bill.id,
                "amount": str(bill.amount),
                "payment_method": payment_method
            }
        })

    except Bill.DoesNotExist:
        return JsonResponse({
            "status": "error",
            "message": "Bill not found or unauthorized"
        })
    except Exception as e:
        return JsonResponse({
            "status": "error",
            "message": f"Payment failed: {str(e)}"
        })


def view_bill_worker(request):
    worker_id = request.POST.get('id')  # login id
    request_id = request.POST.get('rid')  # request id

    if not worker_id or not request_id:
        return JsonResponse({
            "status": "error",
            "message": "Worker ID or Request ID missing"
        })

    bills = Bill.objects.filter(
        REQUEST__WORKER__user_id=worker_id,
        REQUEST__id=request_id
    )

    bill_list = []
    for bill in bills:
        bill_list.append({
            "id": bill.id,
            "amount": bill.amount,
            "status": bill.status
        })

    return JsonResponse({"status": "ok", "data": bill_list})


import random
# from vehicleds import settings
from django.core.mail import send_mail


#######################forgotpassword###########################
def ForgotPassword(request):
    return render(request, 'forgot_password.html')


def forgotPassword_otp(request):
    if 'email' in request.POST:
        request.session['email'] = request.POST['email']
    email = request.session['email']
    try:
        user = User.objects.get(email=email)
    except User.DoesNotExist:
        messages.warning(request, 'Email doesnt match')
        return redirect('/myapp/logins/')
    otp = random.randint(100000, 999999)
    request.session['otp'] = str(otp)
    request.session['email'] = email

    send_mail('Your Verification Code',
              f'Your verification code is {otp}',
              settings.EMAIL_HOST_USER,
              [email],
              fail_silently=False)
    messages.success(request, 'OTP sent To your Mail')
    return redirect('/myapp/verifyOtp/')

def verifyOtp(request):
    return render(request,'otpverification.html')

def verifyOtpPost(request):
    entered_otp = request.POST['entered_otp']
    if request.session.get('otp') == entered_otp:
        messages.success(request, 'otp verified')
        return redirect('/myapp/new_password/')
    else:
        messages.warning(request, 'Invalid OTP!!')
        return redirect('/myapp/logins/')

def new_password(request):
    return render(request, 'new_password.html')

def changePassword(request):
    newpassword = request.POST['newPassword']
    confirmPassword = request.POST['confirmPassword']
    if newpassword == confirmPassword:
        email = request.session.get('email')
        user = User.objects.get(email=email)
        user.set_password(confirmPassword)
        user.save()
        messages.success(request, 'Password Updated Successfully')
        return redirect('/myapp/logins')
    else:
        messages.warning(request, 'The password doesnt match!!')
        return redirect('/myapp/new_password/')


def forgotpasswordflutter(request):
    email = request.POST['email']
    try:
        user = User.objects.get(email=email)
    except User.DoesNotExist:
        return JsonResponse({'status': 'error', 'message': 'Email not found'})

    otp = random.randint(100000, 999999)
    PasswordResetOTP.objects.create(email=email, otp=otp)

    send_mail('Your Verification Code',
              f'Your verification code is {otp}',
              settings.EMAIL_HOST_USER,
              [email],
              fail_silently=False)
    return JsonResponse({'status': 'ok', 'message': 'OTP sent'})


def verifyOtpflutterPost(request):
    email = request.POST['email']
    entered_otp = request.POST['entered_otp']
    otp_obj = PasswordResetOTP.objects.filter(email=email).latest('created_at')
    if otp_obj.otp == entered_otp:
        return JsonResponse({'status': 'ok'})
    else:
        return JsonResponse({'status': 'error'})


def changePasswordflutter(request):
    email = request.POST['email']
    newpassword = request.POST['newPassword']
    confirmPassword = request.POST['confirmPassword']
    if newpassword == confirmPassword:
        try:
            user = User.objects.get(email=email)
            user.set_password(confirmPassword)
            user.save()
            return JsonResponse({'status': 'ok'})
        except User.DoesNotExist:
            return JsonResponse({'status': 'error', 'message': 'User not found'})
    else:
        return JsonResponse({'status': 'error', 'message': 'Passwords do not match'})


#
# from joblib import load
# import numpy as np
# import librosa
# import os
# import datetime
# from django.shortcuts import render
# from django.views.decorators.csrf import csrf_exempt
#
# # audio_model = load(r"E:\New folder\AUTISM_DETECTION\myapp\AutismDecisionTree.joblib")
#
# def extract_features(audio_path):
#     y, sr = librosa.load(audio_path, sr=16000)
#     mfcc = librosa.feature.mfcc(y=y, sr=sr, n_mfcc=14)
#     return np.mean(mfcc.T, axis=0)
#
# def check_audio(audio_path):
#     features = extract_features(audio_path).reshape(1, -1)
#     prediction = audio_model.predict(features)[0]
#     return "Autism is Positive" if prediction == 1 else "Autism is Negative"
#
# @csrf_exempt
# def check_audio(request):
#     file = request.FILES['file']
#     if not file:
#         return JsonResponse({'status':'error',"msg":"No File Upload"})
#
#     ext = os.path.splitext(file.name)[1].lower()
#     save_dir = "media/uploads"
#     os.makedirs(save_dir, exist_ok=True)
#
#     filename = datetime.datetime.now().strftime("%Y%m%d%H%M%S") + ext
#     path = os.path.join(save_dir, filename)
#
#     with open(path, 'wb+') as f:
#         for chunk in file.chunks():
#             f.write(chunk)
#
#     if ext in ['.wav', '.mp3', '.ogg']:
#         msg = check_audio(path)
#     else:
#         msg = "Unsupported format"
#
#     return JsonResponse({'status':'ok',"msg":msg})

from joblib import load
import numpy as np
import librosa
import os
import datetime
from django.http import JsonResponse
from django.views.decorators.csrf import csrf_exempt



def extract_features(audio_path):
    y, sr = librosa.load(audio_path, sr=16000)
    mfcc = librosa.feature.mfcc(y=y, sr=sr, n_mfcc=14)
    return np.mean(mfcc.T, axis=0)

import librosa


def extract_mfcc(file_path, n_mfcc=40, max_len=78):
    y, sr = librosa.load(file_path, sr=None)
    mfcc = librosa.feature.mfcc(y=y, sr=sr, n_mfcc=n_mfcc)
    if mfcc.shape[1] < max_len:
        pad_width = max_len - mfcc.shape[1]
        mfcc = np.pad(mfcc, pad_width=((0, 0), (0, pad_width)), mode='constant')
    else:
        mfcc = mfcc[:, :max_len]
    mfcc = (mfcc - np.mean(mfcc, axis=1, keepdims=True)) / (
        np.std(mfcc, axis=1, keepdims=True) + 1e-8
    )
    return mfcc.T


import os
import datetime
import numpy as np
from django.http import JsonResponse
from django.views.decorators.csrf import csrf_exempt

def predict_audio(audio_path):
    import tensorflow as tf

    model_path = os.path.join(settings.BASE_DIR, "myapp", "cnn_model.keras")
    audio_model = tf.keras.models.load_model(model_path)
    features = extract_mfcc(audio_path)
    features = features[np.newaxis, :, :]
    preds = audio_model.predict(features)
    class_index = int(np.argmax(preds, axis=1)[0])
    confidence = float(np.max(preds))

    print(f"Predictions: {preds}")
    print(f"Class: {class_index + 1}, Confidence: {confidence:.4f}")

    return {
        "class": class_index + 1,
        "confidence": confidence
    }
from .predict_function_final import predict_audio_fn
@csrf_exempt
def check_audio(request):
    if request.method != "POST":
        print("...................")
        return JsonResponse({'status': 'error', 'msg': 'Invalid request method'}, status=405)

    if 'file' not in request.FILES:
        print("============")
        return JsonResponse({'status': 'error', 'msg': 'No file uploaded'}, status=400)

    uploaded_file = request.FILES['file']
    ext = os.path.splitext(uploaded_file.name)[1].lower()
    print(request.FILES )
    if ext not in ['.wav', '.mp3', '.ogg']:
        print("/////////////////////////////////////")
        return JsonResponse({'status': 'error', 'msg': 'Unsupported file format'}, status=400)

    # Save temporarily
    save_dir = "media/uploads"
    os.makedirs(save_dir, exist_ok=True)
    filename = datetime.datetime.now().strftime("%Y%m%d%H%M%S%f") + ext
    path = os.path.join(save_dir, filename)

    with open(path, 'wb+') as f:
        for chunk in uploaded_file.chunks():
            f.write(chunk)

    # Predict
    try:
        result = predict_audio_fn(path)
    except Exception as e:
        os.remove(path)
        print(e)
        return JsonResponse({'status': 'error', 'msg': f'Prediction error: {str(e)}'}, status=500)

    os.remove(path)
    return JsonResponse({'status': 'success', 'result': result[0]})



