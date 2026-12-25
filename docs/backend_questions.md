# Backend questions and answers (practise these aloud)

**1. What does your part do?**
It is the server between the app and the model. It takes the photo and the answers, asks the model for a
score, applies our safety rules and sends back Green, Yellow or Red.

**2. Why do rules come after the model?**
The model only estimates yellowness from a photo. It cannot know danger signs, and it was trained on a small
set of babies. Hand-written rules always have the final say, so the model never decides alone.

**3. Why does a danger sign beat the score?**
A baby who will not feed or has fits needs a hospital whatever the photo looks like. A danger sign gives Red
and needs no photo at all.

**4. What happens to the photo?**
It goes to the server over https, is read in memory, scored and thrown away. Our code never saves or prints
it. No name or phone number is asked.

**5. What if there is no internet?**
This prototype needs internet because the model runs on the server. Running it on the phone, offline, is
our next step.

**6. What if the result is wrong?**
It was built to miss almost no jaundiced babies: on 149 test babies it caught 176 of 177 jaundiced photos. The
cost is many false alarms: it cleared only 111 of 270 normal photos. It can also miss yellow eyes when the skin
looks normal, so Green still says to see a health worker if you are worried.

**7. Who checked the rules?**
No clinician has reviewed them yet. That is our first next step.

**8. Was it tested on Nepali babies?**
No. The training and test babies are from one hospital in China. Darker skin and different light were only
simulated. A pilot with a Nepali hospital and blood tests is needed.

**9. What if the free server is asleep during the demo?**
A monitor calls it every 5 minutes so it stays awake, and we open it before presenting. If it still fails we
switch to our laptop server through a tunnel in under 3 minutes.

**10. Is this AI?**
Yes. A small trained model reads the skin colour and the baby's age. The safety rules are separate, written by
hand and tested with 17 automatic checks.