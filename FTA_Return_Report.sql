/* A quick report to show any outstanding FTAs that have been returned in the last day. This allows us to cancel any pending surgeries or appointments so that we can reuse those appointment slots.  */


SELECT
    impound_no,
    intake_type,
    intake_subtype,
    intake_date,
    animal_id,
    animal_source,
    reason
FROM
    Sysadm.kennel
WHERE
    animal_source = 'shelter'
    AND (intake_type = 'FOSTER' AND intake_subtype = 'ADOPT')
    WHERE intake_date >= DATEADD(day, -1, CAST(GETDATE() AS DATE))


/* This report then gets sent as an email, details here.
Email title: FTA Return Report - Please cancel all pending surgeries

Email Text: 

----------------------------------------------------------------------------------------------------------------------------------

This report contains all outstanding FTAs , that were returned to the shelter yesterday. Follow the steps below to cancel their surgery appointments and free up the schedule.

Step 1: Verify the Animal's Return in Chameleon
Using the Animal ID (AID) from this report, look up the animal in Chameleon to confirm its return status is accurate.

Step 2: Cancel the Appointment in Chameleon
Navigate to the animal's profile and open the Treatment Window.
Find any future appointments listed with the visit type 'SX FOSTER'.
For the correct appointment, change the Visit Reason field to 'SX CANCEL'.
Press F8 to save the changes.

Step 3: Clear the Appointment from the Surgery Spreadsheets
Open the surgery schedule spreadsheets for both TAF and Affordable Animal Surgery.
In each sheet, use the advanced search function (Ctrl + H) to locate the animal's AID.
If an appointment is found, clear all information in that row to make the slot available for another animal.

Step 4: Reply to this email with the word "done" to let others know it is already completed. 

Note: Always double-check the AID before deleting a scheduled appointment to prevent errors.
----------------------------------------------------------------------------------------------------------------------------------

*/





