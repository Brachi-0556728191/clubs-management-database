----------פרויקט - מסד נתומים מרכז חוגים--------------------

-----שמביא את כל הנתונים מטבלאות view-----
--[actualClubs], [enrollees],[OurClubs] ,[Registration]
create view allDetails as
select
[dbo].[enrollees].id as'enrolleId',[lastName]+' '+[firstName]as 'full name',[phoneE],[addressE],[emailE],
[dbo].[Registration].id as 'RegistrationId',[actualClubsId],[enrolleeId],[notesR],[dateR],
[dbo].[OurClubs].id as 'OurClubsId',[ClubName],[dbo].[OurClubs].[TypeID] as'e',[dbo].[OurClubs].[crowdId] ,[prise],[amountLessons],[meetCount],[Describe],
[dbo].[actualClubs].id as 'id_actualClub',[ClubId],[leaderId],[OpeningDate],[dayC],[hourC],[roomNum],[notesC],[amountEnrollee]
from
[dbo].[enrollees]
 join [dbo].[Registration]
on
[dbo].[Registration].enrolleeId=[dbo].[enrollees].id 
 join
[dbo].[actualClubs]
on [dbo].[Registration].actualClubsId=[dbo].[actualClubs].id
 join
[dbo].[OurClubs]
on
[dbo].[actualClubs].ClubId=[dbo].[OurClubs].Id
--שורת הפעלה
select * from [dbo].[allDetails]
--------------------------------------------------------------------------------------------------------------------
--------  פרוצדורה דרכה משנים את יום החוג  -------
--מדריכה שרוצה להחליף את יום החוג 
--יש לבדוק שיום זה לא מתנגש לאף אחת מתלמידות החוג עם חוג אחר
alter procedure changeDay(@clubid smallint , @day varchar(15), @hour varchar(6)) as
begin
    update actualClubs set [dayC]=@day, [hourC]=@hour where [id]=@clubid
end

--הטריגר שמופעל בעת הפעלת פרוצדורה שינוי יום ושעה
--הטריגר בודק ע"י זימון הפונקציה פרסון_אין
--האם קיימים תלמידים בחוג שבו רוצים להחליף יום/ שעה שמשתתפים באותו הזמן בחוג אחר   
alter trigger changeDay1 on actualClubs after update as
 begin
 if UPDATE (dayC) or UPDATE([hourC])--בעת עדכון יום/ שעה
 begin
 declare @day varchar(15)
select @day=dayC from inserted 

declare @hour varchar(6)
select @hour=hourC from inserted 

declare @acid smallint
select @acid=id from deleted 
select * from dbo.personIn(@acid,@day,@hour)where dayc=@day and hourc=@hour--שליחת הפרמטרים לפונקציה

if (@@ROWCOUNT!=0)--אם הפונקציה לא החזירה שורות
begin
rollback
print 'לא ניתן להחליף את יום ושעות החוג'
end
else
print' התבצע בהצלחה, החוג הועבר ליום: '+ @day +' ב: '+ @hour
 end
 end


 --פונקציה המחזירה טבלה של כל האנשים שמשתתפים בחוג ספציפי
 --אם החוג מתקיים ביום ובשעה אליו רוצים להעביר את החוג
alter function personIn(@acId smallint, @day varchar(15), @hour varchar(6))
returns @t table([enrolleeId] smallint,enrolleeI smallint,[dayC] varchar(15),[hourC] varchar(6)) as
 begin
 insert into @t 
 select * from (
 --רשימת תלמידי חוג
select[enrolleeId] from [dbo].[Registration]
where [actualClubsId]=@acId )q1
join
(
--רשימת פרטי  התלמידים המשתתפים בחוג
select [enrolleeId], [dayC],[hourC] from [dbo].[actualClubs] join [dbo].[Registration]
on [dbo].[actualClubs].id=[dbo].[Registration].actualClubsId
where dayc=@day and hourc=@hour
)q2
on q1.[enrolleeId]=q2.enrolleeId
return
end
--הפעלת הפרוצדורה 
exec changeDay 10,'ראשון','ערב'

-----------------------------------------------------------------------------------------------------------------

--פרוצדורה המוחקת את המידע השייך לחוג מטבלת חוגים בפועל ומטבלת נרשמים 
--לחוגים שמתאריך פתחתם, בהתאם לכמות השיעורים - הסתיימו
alter procedure dell (@clubname varchar(15)) as
begin
--הגדרת כמות מפגשים לחוג הנוכחי
declare @meetC smallint
select @meetC=[meetCount] from [dbo].[OurClubs] where [ClubName]=@clubname
--הגדרת כמות חודשים לחוג הנוכחי
declare @monthC smallint
set @monthC=@meetC/4
--תמחק מטבלת registration 
--את כל התלמידים שרשומים לחוג הנוכחי באם החוג נגמר
delete [dbo].[Registration] where actualClubsId in 
(select [actualClubsId] from[dbo].[allDetails] where [ClubName]=@clubname 
and datediff(month,[OpeningDate],getdate())>=@monthC)

delete [dbo].[actualClubs] where datediff(month,[OpeningDate],getdate())>=@monthC and [ClubId] in
(select [id] from [dbo].[OurClubs] where [ClubName]=@clubname)
end

--הסמן עובר על טבלת החוגים שלנו, ומפעיל את הפרוצדורה הנ"ל לכל חוג
declare  DellC cursor for 
select  [ClubName] from [dbo].[OurClubs]
open DellC
declare @club varchar(15)
fetch next from DellC into @club
while @@FETCH_STATUS=0
begin
	exec dell @club	--קריאה לפרוצדורה
	fetch next from DellC into @club
end
close  DellC 
deallocate  DellC

-------------------------------------------------------------------------------------------------------------------

--בדיקה האם יש מקום בחוג זה(תפוסה מלאה של חוג היא 15 תלמידים),
--ועדכון אוטמטי של שדה כמות נרשמים בטבלת חוגים בפועל 

alter trigger amountStudent on [dbo].[Registration] after insert as
begin
--הגדרה לקוד חוג
declare @acid smallint
select @acid= [actualClubsId] from inserted
--הגדרה לכמות נרשמים לחוג הנ"ל
declare @amrg smallint
select @amrg= [amountEnrollee]  from [dbo].[actualClubs] where [id]=@acid
--בדיקה האם יש מקום בחוג ברגע שיש יותר מ- 15 לא נותן להירשם
if @amrg>14
begin
print 'אין מקום בחוג זה'
rollback
end
else
print'הצטרפת בהצלחה'

--הוספת נרשם לכמות הנרשמים בטבלת חוגים בפועל
update a
set [amountEnrollee]+=1 
from [dbo].[actualClubs] a
join inserted i 
on a.id=i.actualClubsId
where a.[id]=@acid
end
--שורת הפעלה לטריגר
insert into [dbo].[Registration] ([enrolleeId],[actualClubsId]) values (101,3)
select [amountEnrollee] from[dbo].[actualClubs]

--------------------------------------------------------------------------------------------------------------

--פונקציה המביאה את המידע עבור שני החוגים הזולים בהתאם לסוג החוגת וקהל היעד שהתקבלו
alter function cheap111(@typeName varchar(15), @crowd varchar(20)) 
returns table as
return
select * from
(select row_number()--הראו_נמבר ממספר כל סוג של חוג בהתאם לקהל יעד מהמחיר הזול ליקר  
over (partition by [TypeName],[crowdName] order by [prise])priceList
,[TypeName],[ClubName],[prise],[crowdName],
case [TypeName]--הערה לכל סוג חוג
when 'אומנות' then 'המחיר כולל חומרים '
when 'ספורט' then 'יש להצטיד במכנסי התעמלות '
when 'אומנויות הבמה' then 'הופעה מקצועית בסיום החוג '
when 'מחשב' then 'מרצות ממיטב החזקות בתחום '
when 'קולינרי' then 'קבלת תעודה מטעם הקמפוס הקולינרי '
when 'נגינה' then 'קונצרט מקצועי בסיום החוג'
end  'notes'
from [dbo].[typeOfClubs] join [dbo].[OurClubs]
on[dbo].[typeOfClubs].id=[dbo].[OurClubs].TypeID
join[dbo].[crowds] on 
[dbo].[OurClubs].crowdId=[dbo].[crowds].id)q1
where priceList<=2 and [TypeName]=@typeName and [crowdName]= @crowd --שני החוגים הזולים
--הפעלת הפונקציה
select* from dbo.cheap111('אומנות','גיל הרך')

-----------------------------------------------------------------------------------------------------------------

--המדיכה מכניסה את שמה, את היום והשעה, ומקבלת את החוג ומספר החדר בו הוא מתקיים

alter function room(@leaderName varchar(15),@day varchar(10),@hour varchar(20))
returns varchar(40) as
begin
--הגדרת מספר החדר
declare @r smallint 
select @r=[roomNum] from [dbo].[actualClubs] join [dbo].[leader]
on [dbo].[actualClubs].leaderId=[dbo].[leader].id
join [dbo].[OurClubs]
on [dbo].[OurClubs].id=[dbo].[actualClubs].ClubId
where [nameL]=@leaderName and [dayC]=@day and [hourC]=@hour
--הגדרת שם חוג
declare @clubNme varchar(30)
select @clubNme=[ClubName] from [dbo].[actualClubs] join [dbo].[leader]
on [dbo].[actualClubs].leaderId=[dbo].[leader].id
join [dbo].[OurClubs]
on [dbo].[OurClubs].id=[dbo].[actualClubs].ClubId
where [nameL]=@leaderName and [dayC]=@day and [hourC]=@hour
return 'חוג  '+@clubNme+'  בחדר:  '+cast(@r as varchar(15))--המרה למספר החדר
end
--הפעלת הפונקציה
print dbo.room('חוי כהן','שלישי','בוקר')

------------------------------------------------------------------------------------------------------------

--פונקציה שמחזירה טבלה בה מסוכם לכל משפחה את הסכום לתשלום 
--מלבד אלו שבני משפחותיהם מדריכים במרכז חוגים, הם אינם צריכים לשלם
alter function payMent()
returns @t table (lastName varchar(15),emailE varchar(22),sumP int )as 
begin
insert into @t
--סיכום לכל משפחה כמה עליה לשלם
select [lastName],[emailE],sum([prise]) as 'sum price' from 
[dbo].[OurClubs] join [dbo].[actualClubs]
on [dbo].[OurClubs].id=[dbo].[actualClubs].ClubId
join [dbo].[Registration]
on[dbo].[actualClubs].id=[dbo].[Registration].actualClubsId
join [dbo].[enrollees]
on [dbo].[Registration].enrolleeId=[dbo].[enrollees].id
group by [emailE],[lastName] having sum([prise])!=0
except--מלבד
--הסכום לתשלום של משתתפי החוד שאחד מבי המשפחה שלהם מדריך
select [lastName],[emailE],sum([prise]) as 'sum price'
from
[dbo].[OurClubs] join [dbo].[actualClubs]
on [dbo].[OurClubs].id=[dbo].[actualClubs].ClubId
join [dbo].[Registration]
on[dbo].[actualClubs].id=[dbo].[Registration].actualClubsId
join [dbo].[enrollees]
on [dbo].[Registration].enrolleeId=[dbo].[enrollees].id

where [emailE]in (select [emailL] from[dbo].[leader])
group by [emailE],[lastName]
return
end
--having sum([prise])!=0 
select * from dbo.payMent()

-------------------------------------------------------------------------------------------------------------------
---מערכת שעות לתלמידות החוג
--לא הצלחנו להכניס את החוגים של הבת לשורה אחת בטבלה
--כלומר באם בת משתתפת ביותר מחוג אחד הפייבוט מחזיר בטבלה שתי שורות בעבורה
--ולא שם בשורה אחת את כל החוגים לכל תלמידה 
--(.בגלל שזה לא עבד לא התיחחסנו עדיין לאפשרות שבת משתתפת באותו יום בכמה חוגים, בשעות שונות)
select [full_name],[ראשון],[שני],[שלישי],[רביעי],[חמישי],[שישי]
from 
(select [firstName]+ ' '+[lastName] as 'full_name', ClubName,[dayC],[hourC]
from
[dbo].[enrollees]
 join [dbo].[Registration]
on
[dbo].[Registration].enrolleeId=[dbo].[enrollees].id 
 join
[dbo].[actualClubs]
on [dbo].[Registration].actualClubsId=[dbo].[actualClubs].id
 join
[dbo].[OurClubs]
on
[dbo].[actualClubs].ClubId=[dbo].[OurClubs].Id
--group by
)p
PIVOT (max([ClubName]) for [dayC] in ([ראשון],[שני],[שלישי],[רביעי],[חמישי],[שישי]) )as schedule



