from django.db import models
from django.contrib.auth.models import User

# Create your models here.
class Worker(models.Model):
    user=models.ForeignKey(User,on_delete=models.CASCADE)
    name=models.CharField(max_length=100)
    email=models.CharField(max_length=100)
    place=models.CharField(max_length=100)
    district=models.CharField(max_length=100)
    status=models.CharField(max_length=100)
    pincode=models.CharField(max_length=100)
    phone=models.CharField(max_length=100)
    dob=models.CharField(max_length=100)
    gender=models.CharField(max_length=100)
    photo = models.FileField()
    proof = models.FileField()
    latitude=models.CharField(max_length=500)
    longitude=models.CharField(max_length=500)

class Usertable(models.Model):
    user=models.ForeignKey(User,on_delete=models.CASCADE)
    name=models.CharField(max_length=100)
    email=models.CharField(max_length=100)
    place=models.CharField(max_length=100)
    district=models.CharField(max_length=100)
    photo=models.FileField()
    pincode=models.CharField(max_length=100)
    phone=models.CharField(max_length=100)
    latitude=models.CharField(max_length=500)
    longitude=models.CharField(max_length=500)

class Complaint(models.Model):
    USER=models.ForeignKey(Usertable,on_delete=models.CASCADE,default='')
    complaint=models.CharField(max_length=500)
    reply=models.CharField(max_length=200)
    date=models.DateField()
    status=models.CharField(max_length=100,default='')


class Review(models.Model):
    USER=models.ForeignKey(Usertable,on_delete=models.CASCADE,default='')
    WORKER=models.ForeignKey(Worker,on_delete=models.CASCADE)
    date=models.DateField()
    review=models.CharField(max_length=100)
    rating=models.CharField(max_length=100)

class Request(models.Model):
    USER=models.ForeignKey(Usertable,on_delete=models.CASCADE,default='')
    date=models.DateField()
    WORKER=models.ForeignKey(Worker,on_delete=models.CASCADE)
    Status=models.CharField(max_length=100)

class Bill(models.Model):
    REQUEST=models.ForeignKey(Request,on_delete=models.CASCADE)
    amount=models.CharField(max_length=100)
    status=models.CharField(max_length=100)

class Chat(models.Model):
    date=models.DateField()
    message=models.CharField(max_length=500)
    FROM=models.ForeignKey(User,on_delete=models.CASCADE,related_name='from_id')
    TO=models.ForeignKey(User,on_delete=models.CASCADE,related_name='to_id')
    time=models.CharField(max_length=100)

class Chatbot(models.Model):
    USER=models.ForeignKey(Usertable,on_delete=models.CASCADE,default='')
    date=models.DateField()
    question=models.CharField(max_length=100)
    answer=models.TextField()


class Feedback_table(models.Model):
    USER=models.ForeignKey(Usertable,on_delete=models.CASCADE,default='')
    date=models.DateField()
    feedback=models.CharField(max_length=100)

class PasswordResetOTP(models.Model):
    email = models.EmailField()
    otp = models.CharField(max_length=6)
    created_at = models.DateTimeField(auto_now_add=True)

