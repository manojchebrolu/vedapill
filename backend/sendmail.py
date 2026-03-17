import smtplib

def send(r):
    server = smtplib.SMTP('smtp.gmail.com', 587)
    server.starttls()
    username='manojchebrolu72@gmail.com'
    password='hiwr atqa gqlf yadg'
    # Use your email and app password here
    server.login(username, password)

    # Compose email
    sender = 'manojchebrolu72@gmail.com'
    receiver = r
    message = 'your accept your application\n\n your password is 12345678.\n\nplease make sure change your password'

    server.sendmail(sender, receiver, message)
    print('Mail sent')
