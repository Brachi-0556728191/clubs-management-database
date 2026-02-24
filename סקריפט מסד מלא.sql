USE [clubs]
GO
/****** Object:  UserDefinedFunction [dbo].[cheap]    Script Date: 24/03/2025 17:15:27 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE function [dbo].[cheap](@typeName varchar(15), @crowd varchar(20)) 
returns varchar(20) as
begin

declare @p int
select @p=min([prise]) from [dbo].[typeOfClubs] join [dbo].[OurClubs]
on[dbo].[typeOfClubs].id=[dbo].[OurClubs].TypeID
join[dbo].[crowds] on 
[dbo].[OurClubs].crowdId=[dbo].[crowds].crowdId
where [TypeName]=@typeName and [crowdName]=@crowd
declare @c varchar(15)
select @c= [ClubName] from [dbo].[typeOfClubs] join [dbo].[OurClubs]
on[dbo].[typeOfClubs].id=[dbo].[OurClubs].TypeID
join[dbo].[crowds] on 
[dbo].[OurClubs].crowdId=[dbo].[crowds].crowdId
where [TypeName]=@typeName and[crowdName] =@crowd
declare @s varchar(50)
set @p=CAST(@p AS varchar(10))
set @s=@c+' המחיר: '+ cast(@p as varchar(5))
 
return @s
end
GO
/****** Object:  UserDefinedFunction [dbo].[payMent]    Script Date: 24/03/2025 17:15:27 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

create function [dbo].[payMent]()
returns @t table (lastName varchar(15),emailE varchar(22),sumP int )as 
begin
insert into @t
select [lastName],[emailE],sum([prise]) as 'sum price' from 
[dbo].[OurClubs] join [dbo].[actualClubs]
on [dbo].[OurClubs].id=[dbo].[actualClubs].ClubId
join [dbo].[Registration]
on[dbo].[actualClubs].id=[dbo].[Registration].actualClubsId
join [dbo].[enrollees]
on [dbo].[Registration].enrolleeId=[dbo].[enrollees].id
group by [emailE],[lastName] having sum([prise])!=0
except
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
GO
/****** Object:  UserDefinedFunction [dbo].[personIn]    Script Date: 24/03/2025 17:15:27 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE function [dbo].[personIn](@acId smallint, @day varchar(15), @hour varchar(6))
returns @t table([enrolleeId] smallint,enrolleeI smallint,[dayC] varchar(15),[hourC] varchar(6)) as
 begin
 insert into @t 
 select * from (
 --רשימת תלמידי חוג
select[enrolleeId] from [dbo].[Registration]
where [actualClubsId]=@acId )q1
join
(
--רשימת פרטי  של  כל תלמיד
select [enrolleeId], [dayC],[hourC] from [dbo].[actualClubs] join [dbo].[Registration]
on [dbo].[actualClubs].id=[dbo].[Registration].actualClubsId
where dayc=@day and hourc=@hour and actualClubs.id != @acId 
)q2
on q1.[enrolleeId]=q2.enrolleeId

--print @day
return
end

 
GO
/****** Object:  UserDefinedFunction [dbo].[room]    Script Date: 24/03/2025 17:15:27 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE function [dbo].[room](@leaderName varchar(15),@day varchar(10),@hour varchar(20))
returns varchar(40) as
begin
declare @r smallint 
select @r=[roomNum] from [dbo].[actualClubs] join [dbo].[leader]
on [dbo].[actualClubs].leaderId=[dbo].[leader].leaderId
join [dbo].[OurClubs]
on [dbo].[OurClubs].id=[dbo].[actualClubs].ClubId
where [nameL]=@leaderName and [dayC]=@day and [hourC]=@hour
declare @clubNme varchar(30)
select @clubNme=[ClubName] from [dbo].[actualClubs] join [dbo].[leader]
on [dbo].[actualClubs].leaderId=[dbo].[leader].leaderId
join [dbo].[OurClubs]
on [dbo].[OurClubs].id=[dbo].[actualClubs].ClubId
where [nameL]=@leaderName and [dayC]=@day and [hourC]=@hour
return 'חוג  '+@clubNme+'  בחדר:  '+cast(@r as varchar(15))
end
GO
/****** Object:  Table [dbo].[crowds]    Script Date: 24/03/2025 17:15:27 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[crowds](
	[id] [smallint] IDENTITY(1000,1000) NOT NULL,
	[crowdName] [varchar](20) NULL,
 CONSTRAINT [PK__crowds__DB0EA32B5DF10B97] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[OurClubs]    Script Date: 24/03/2025 17:15:27 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[OurClubs](
	[id] [smallint] IDENTITY(10,1) NOT NULL,
	[ClubName] [varchar](30) NULL,
	[TypeID] [smallint] NULL,
	[crowdId] [smallint] NULL,
	[prise] [int] NULL,
	[amountLessons] [int] NULL,
	[meetCount] [int] NULL,
	[Describe] [varchar](50) NULL,
 CONSTRAINT [PK__OurClubs__D35058E75B8C63C2] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[typeOfClubs]    Script Date: 24/03/2025 17:15:27 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[typeOfClubs](
	[id] [smallint] IDENTITY(100,100) NOT NULL,
	[TypeName] [varchar](25) NULL,
PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  UserDefinedFunction [dbo].[cheap111]    Script Date: 24/03/2025 17:15:27 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE function [dbo].[cheap111](@typeName varchar(15), @crowd varchar(20)) 
returns table as
return
select * from
(select row_number()
over (partition by [TypeName],[crowdName] order by [prise])priceList
,[TypeName],[ClubName],[prise],[crowdName],
case [TypeName]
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
[dbo].[OurClubs].crowdId=[dbo].[crowds].crowdId)q1
where priceList<=2 and [TypeName]=@typeName and [crowdName]= @crowd
GO
/****** Object:  Table [dbo].[actualClubs]    Script Date: 24/03/2025 17:15:27 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[actualClubs](
	[id] [smallint] IDENTITY(1,1) NOT NULL,
	[ClubId] [smallint] NULL,
	[leaderId] [smallint] NULL,
	[OpeningDate] [date] NULL,
	[dayC] [varchar](15) NULL,
	[hourC] [varchar](6) NULL,
	[roomNum] [smallint] NULL,
	[notesC] [varchar](50) NULL,
	[amountEnrollee] [int] NULL,
PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[enrollees]    Script Date: 24/03/2025 17:15:27 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[enrollees](
	[id] [varchar](9) NOT NULL,
	[lastName] [varchar](15) NULL,
	[firstName] [varchar](15) NULL,
	[phoneE] [varchar](10) NULL,
	[addressE] [varchar](30) NULL,
	[crowdId] [smallint] NULL,
	[emailE] [varchar](22) NULL,
 CONSTRAINT [PK_enrollees] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Registration]    Script Date: 24/03/2025 17:15:27 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Registration](
	[id] [smallint] IDENTITY(100,10) NOT NULL,
	[actualClubsId] [smallint] NULL,
	[enrolleeId] [varchar](9) NULL,
	[notesR] [varchar](50) NULL,
	[dateR] [date] NULL,
 CONSTRAINT [PK__Registra__A3DB14352DB52561] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  View [dbo].[allDetails]    Script Date: 24/03/2025 17:15:27 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
create view [dbo].[allDetails] as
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
GO
/****** Object:  Table [dbo].[leader]    Script Date: 24/03/2025 17:15:27 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[leader](
	[id] [smallint] IDENTITY(100,1) NOT NULL,
	[nameL] [varchar](30) NULL,
	[phoneL] [varchar](10) NULL,
	[addressL] [varchar](30) NULL,
	[emailL] [varchar](50) NULL,
PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
SET IDENTITY_INSERT [dbo].[actualClubs] ON 
GO
INSERT [dbo].[actualClubs] ([id], [ClubId], [leaderId], [OpeningDate], [dayC], [hourC], [roomNum], [notesC], [amountEnrollee]) VALUES (2, 37, 110, CAST(N'2025-03-25' AS Date), N'שלישי', N'ערב', 122, NULL, 0)
GO
INSERT [dbo].[actualClubs] ([id], [ClubId], [leaderId], [OpeningDate], [dayC], [hourC], [roomNum], [notesC], [amountEnrollee]) VALUES (10, 11, 101, CAST(N'2025-01-02' AS Date), N'ראשון', N'ערב', 453, NULL, 0)
GO
INSERT [dbo].[actualClubs] ([id], [ClubId], [leaderId], [OpeningDate], [dayC], [hourC], [roomNum], [notesC], [amountEnrollee]) VALUES (13, 11, 102, CAST(N'2025-02-18' AS Date), N'שלישי', N'בוקר', 121, NULL, 0)
GO
INSERT [dbo].[actualClubs] ([id], [ClubId], [leaderId], [OpeningDate], [dayC], [hourC], [roomNum], [notesC], [amountEnrollee]) VALUES (19, 12, 102, CAST(N'2025-07-03' AS Date), NULL, NULL, 122, NULL, 0)
GO
INSERT [dbo].[actualClubs] ([id], [ClubId], [leaderId], [OpeningDate], [dayC], [hourC], [roomNum], [notesC], [amountEnrollee]) VALUES (21, 12, 102, CAST(N'2022-01-02' AS Date), NULL, NULL, 544, NULL, 0)
GO
INSERT [dbo].[actualClubs] ([id], [ClubId], [leaderId], [OpeningDate], [dayC], [hourC], [roomNum], [notesC], [amountEnrollee]) VALUES (22, 14, 103, CAST(N'2024-03-03' AS Date), NULL, NULL, 544, NULL, 0)
GO
INSERT [dbo].[actualClubs] ([id], [ClubId], [leaderId], [OpeningDate], [dayC], [hourC], [roomNum], [notesC], [amountEnrollee]) VALUES (23, 14, 104, CAST(N'2025-08-04' AS Date), NULL, NULL, 122, NULL, 0)
GO
INSERT [dbo].[actualClubs] ([id], [ClubId], [leaderId], [OpeningDate], [dayC], [hourC], [roomNum], [notesC], [amountEnrollee]) VALUES (26, 14, 104, CAST(N'2024-01-09' AS Date), NULL, NULL, 123, NULL, 0)
GO
INSERT [dbo].[actualClubs] ([id], [ClubId], [leaderId], [OpeningDate], [dayC], [hourC], [roomNum], [notesC], [amountEnrollee]) VALUES (28, 15, 104, CAST(N'2021-03-22' AS Date), NULL, NULL, 122, NULL, 0)
GO
INSERT [dbo].[actualClubs] ([id], [ClubId], [leaderId], [OpeningDate], [dayC], [hourC], [roomNum], [notesC], [amountEnrollee]) VALUES (30, 15, 105, CAST(N'2019-01-21' AS Date), NULL, NULL, 987, NULL, 0)
GO
INSERT [dbo].[actualClubs] ([id], [ClubId], [leaderId], [OpeningDate], [dayC], [hourC], [roomNum], [notesC], [amountEnrollee]) VALUES (31, 24, 106, CAST(N'2021-09-09' AS Date), NULL, NULL, 123, NULL, 0)
GO
INSERT [dbo].[actualClubs] ([id], [ClubId], [leaderId], [OpeningDate], [dayC], [hourC], [roomNum], [notesC], [amountEnrollee]) VALUES (32, 25, 107, CAST(N'2011-01-01' AS Date), NULL, NULL, 234, NULL, 0)
GO
INSERT [dbo].[actualClubs] ([id], [ClubId], [leaderId], [OpeningDate], [dayC], [hourC], [roomNum], [notesC], [amountEnrollee]) VALUES (33, 26, 108, CAST(N'2022-02-02' AS Date), NULL, NULL, 123, NULL, 0)
GO
SET IDENTITY_INSERT [dbo].[actualClubs] OFF
GO
SET IDENTITY_INSERT [dbo].[crowds] ON 
GO
INSERT [dbo].[crowds] ([id], [crowdName]) VALUES (1000, N'גיל הרך')
GO
INSERT [dbo].[crowds] ([id], [crowdName]) VALUES (2000, N'נערות')
GO
INSERT [dbo].[crowds] ([id], [crowdName]) VALUES (3000, N'נשים')
GO
INSERT [dbo].[crowds] ([id], [crowdName]) VALUES (4000, N'גיל השלישי')
GO
SET IDENTITY_INSERT [dbo].[crowds] OFF
GO
INSERT [dbo].[enrollees] ([id], [lastName], [firstName], [phoneE], [addressE], [crowdId], [emailE]) VALUES (N'033435678', N'כהן', N'שירה', N'0556728191', NULL, 1000, N'r0453@gmail.com')
GO
INSERT [dbo].[enrollees] ([id], [lastName], [firstName], [phoneE], [addressE], [crowdId], [emailE]) VALUES (N'033437427', N'לוי', N'בתיה', N'0556762546', NULL, 4000, N'abcd3@gmail.com')
GO
INSERT [dbo].[enrollees] ([id], [lastName], [firstName], [phoneE], [addressE], [crowdId], [emailE]) VALUES (N'210987654', N'כהנוביץ', N'רחל', N'0548432902', NULL, 2000, N'3456@gmail.com')
GO
INSERT [dbo].[enrollees] ([id], [lastName], [firstName], [phoneE], [addressE], [crowdId], [emailE]) VALUES (N'215812345', N'יצחקי', N'ברכה', N'0533105566', NULL, 4000, N'qa1233@gmail.com')
GO
INSERT [dbo].[enrollees] ([id], [lastName], [firstName], [phoneE], [addressE], [crowdId], [emailE]) VALUES (N'215864364', N'כהן', N'חנה', N'0556728191', NULL, 3000, N'r0453@gmail.com')
GO
INSERT [dbo].[enrollees] ([id], [lastName], [firstName], [phoneE], [addressE], [crowdId], [emailE]) VALUES (N'215898258', N'לוי', N'שירה', N'0527627896', NULL, 1000, N'www@gmail.com')
GO
INSERT [dbo].[enrollees] ([id], [lastName], [firstName], [phoneE], [addressE], [crowdId], [emailE]) VALUES (N'216123456', N'שיין', N'רות', N'0556789123', NULL, 1000, N'r3@gmail.com')
GO
INSERT [dbo].[enrollees] ([id], [lastName], [firstName], [phoneE], [addressE], [crowdId], [emailE]) VALUES (N'216789543', N'שיין', N'חנה', N'0556789123', NULL, 2000, N'r3@gmail.com')
GO
INSERT [dbo].[enrollees] ([id], [lastName], [firstName], [phoneE], [addressE], [crowdId], [emailE]) VALUES (N'31458586', N'לוי', N'ליבי', N'0527627896', NULL, 2000, N'www@gmail.com')
GO
INSERT [dbo].[enrollees] ([id], [lastName], [firstName], [phoneE], [addressE], [crowdId], [emailE]) VALUES (N'59762285', N'שיין', N'נחמה', N'0556789123', NULL, 3000, N'r3@gmail.com')
GO
SET IDENTITY_INSERT [dbo].[leader] ON 
GO
INSERT [dbo].[leader] ([id], [nameL], [phoneL], [addressL], [emailL]) VALUES (100, N'טל אברהמי', N'0556768979', N'רמות א', NULL)
GO
INSERT [dbo].[leader] ([id], [nameL], [phoneL], [addressL], [emailL]) VALUES (101, N'חוי כהן', N'0527156980', N'נווה יעקב', N'r0453@gmail.com')
GO
INSERT [dbo].[leader] ([id], [nameL], [phoneL], [addressL], [emailL]) VALUES (102, N'לאה לוי', N'0533109876', N'הר נוף', N'')
GO
INSERT [dbo].[leader] ([id], [nameL], [phoneL], [addressL], [emailL]) VALUES (103, N'שני מור', N'0527674455', N'בית וגן', NULL)
GO
INSERT [dbo].[leader] ([id], [nameL], [phoneL], [addressL], [emailL]) VALUES (104, N'תמר שור', N'0556763434', N'עזרת תורה', NULL)
GO
INSERT [dbo].[leader] ([id], [nameL], [phoneL], [addressL], [emailL]) VALUES (105, N'יעל תורגמן', N'0533145678', N'גאולה', NULL)
GO
INSERT [dbo].[leader] ([id], [nameL], [phoneL], [addressL], [emailL]) VALUES (106, N'שירה קוק', N'0583241567', N'הר חומה', NULL)
GO
INSERT [dbo].[leader] ([id], [nameL], [phoneL], [addressL], [emailL]) VALUES (107, N'רחל שיינר', N'0504107869', N'מטרסדורף', NULL)
GO
INSERT [dbo].[leader] ([id], [nameL], [phoneL], [addressL], [emailL]) VALUES (108, N'אילה פקשר ', N'0583215768', N'רמת שלמה', NULL)
GO
INSERT [dbo].[leader] ([id], [nameL], [phoneL], [addressL], [emailL]) VALUES (109, N'מלי שיין', N'0548553456', N'רמות ג', NULL)
GO
INSERT [dbo].[leader] ([id], [nameL], [phoneL], [addressL], [emailL]) VALUES (110, N'ליאורה נרקיס', N'0527112345', N'רמות פולין', NULL)
GO
INSERT [dbo].[leader] ([id], [nameL], [phoneL], [addressL], [emailL]) VALUES (111, N'רינה בק', N'0533148687', N'גבעת שאול', NULL)
GO
SET IDENTITY_INSERT [dbo].[leader] OFF
GO
SET IDENTITY_INSERT [dbo].[OurClubs] ON 
GO
INSERT [dbo].[OurClubs] ([id], [ClubName], [TypeID], [crowdId], [prise], [amountLessons], [meetCount], [Describe]) VALUES (10, N'הכרת המחשב', 500, 2000, NULL, 3, 8, NULL)
GO
INSERT [dbo].[OurClubs] ([id], [ClubName], [TypeID], [crowdId], [prise], [amountLessons], [meetCount], [Describe]) VALUES (11, N'סריגה', 100, 4000, 120, 2, 6, NULL)
GO
INSERT [dbo].[OurClubs] ([id], [ClubName], [TypeID], [crowdId], [prise], [amountLessons], [meetCount], [Describe]) VALUES (12, N'איור דמויות', 100, 2000, 150, 2, 16, NULL)
GO
INSERT [dbo].[OurClubs] ([id], [ClubName], [TypeID], [crowdId], [prise], [amountLessons], [meetCount], [Describe]) VALUES (13, N'תכשיטנות', 100, 3000, 300, 1, 8, NULL)
GO
INSERT [dbo].[OurClubs] ([id], [ClubName], [TypeID], [crowdId], [prise], [amountLessons], [meetCount], [Describe]) VALUES (14, N'ציור פנדה', 100, 1000, 200, 1, 40, NULL)
GO
INSERT [dbo].[OurClubs] ([id], [ClubName], [TypeID], [crowdId], [prise], [amountLessons], [meetCount], [Describe]) VALUES (15, N'פימו ופלסטלינה', 100, 1000, 170, 1, 40, NULL)
GO
INSERT [dbo].[OurClubs] ([id], [ClubName], [TypeID], [crowdId], [prise], [amountLessons], [meetCount], [Describe]) VALUES (16, N'בלט', 200, 2000, 150, 2, 32, NULL)
GO
INSERT [dbo].[OurClubs] ([id], [ClubName], [TypeID], [crowdId], [prise], [amountLessons], [meetCount], [Describe]) VALUES (17, N'מחול', 400, 1000, 150, 2, 12, NULL)
GO
INSERT [dbo].[OurClubs] ([id], [ClubName], [TypeID], [crowdId], [prise], [amountLessons], [meetCount], [Describe]) VALUES (18, N'התעמלות קרקע', 200, 3000, 150, 1, 32, NULL)
GO
INSERT [dbo].[OurClubs] ([id], [ClubName], [TypeID], [crowdId], [prise], [amountLessons], [meetCount], [Describe]) VALUES (19, N'פילאטיס', 200, 3000, 150, 1, 32, NULL)
GO
INSERT [dbo].[OurClubs] ([id], [ClubName], [TypeID], [crowdId], [prise], [amountLessons], [meetCount], [Describe]) VALUES (20, N'הידותרפיה', 200, 4000, 250, 2, 16, NULL)
GO
INSERT [dbo].[OurClubs] ([id], [ClubName], [TypeID], [crowdId], [prise], [amountLessons], [meetCount], [Describe]) VALUES (21, N'בישול', 300, 3000, 300, 2, 24, NULL)
GO
INSERT [dbo].[OurClubs] ([id], [ClubName], [TypeID], [crowdId], [prise], [amountLessons], [meetCount], [Describe]) VALUES (22, N'פטיפורים', 300, 2000, 350, 3, 24, NULL)
GO
INSERT [dbo].[OurClubs] ([id], [ClubName], [TypeID], [crowdId], [prise], [amountLessons], [meetCount], [Describe]) VALUES (23, N'אפיה', 300, 1000, 190, 2, 24, NULL)
GO
INSERT [dbo].[OurClubs] ([id], [ClubName], [TypeID], [crowdId], [prise], [amountLessons], [meetCount], [Describe]) VALUES (24, N'פיתוח קול', 400, 2000, 250, 1, 18, NULL)
GO
INSERT [dbo].[OurClubs] ([id], [ClubName], [TypeID], [crowdId], [prise], [amountLessons], [meetCount], [Describe]) VALUES (25, N'משחק', 400, 2000, 300, 2, 40, NULL)
GO
INSERT [dbo].[OurClubs] ([id], [ClubName], [TypeID], [crowdId], [prise], [amountLessons], [meetCount], [Describe]) VALUES (26, N'בימוי והפקה', 400, 3000, 350, 3, 40, NULL)
GO
INSERT [dbo].[OurClubs] ([id], [ClubName], [TypeID], [crowdId], [prise], [amountLessons], [meetCount], [Describe]) VALUES (27, N'עריכת ווידאו', 500, 2000, 300, 3, 24, NULL)
GO
INSERT [dbo].[OurClubs] ([id], [ClubName], [TypeID], [crowdId], [prise], [amountLessons], [meetCount], [Describe]) VALUES (28, N'ציור בשמן', 100, 1000, 250, 1, 24, NULL)
GO
INSERT [dbo].[OurClubs] ([id], [ClubName], [TypeID], [crowdId], [prise], [amountLessons], [meetCount], [Describe]) VALUES (29, N'אורגנית', 600, 1000, NULL, 3, 40, NULL)
GO
INSERT [dbo].[OurClubs] ([id], [ClubName], [TypeID], [crowdId], [prise], [amountLessons], [meetCount], [Describe]) VALUES (30, N'גיטרה', 600, 2000, NULL, 3, 40, NULL)
GO
INSERT [dbo].[OurClubs] ([id], [ClubName], [TypeID], [crowdId], [prise], [amountLessons], [meetCount], [Describe]) VALUES (31, N'חליל צד', 600, 2000, NULL, 3, 40, NULL)
GO
INSERT [dbo].[OurClubs] ([id], [ClubName], [TypeID], [crowdId], [prise], [amountLessons], [meetCount], [Describe]) VALUES (32, N'כינור', 600, 1000, NULL, 3, 40, NULL)
GO
INSERT [dbo].[OurClubs] ([id], [ClubName], [TypeID], [crowdId], [prise], [amountLessons], [meetCount], [Describe]) VALUES (33, N'כינור', NULL, NULL, NULL, NULL, NULL, NULL)
GO
INSERT [dbo].[OurClubs] ([id], [ClubName], [TypeID], [crowdId], [prise], [amountLessons], [meetCount], [Describe]) VALUES (34, N'מפוחית', 600, 4000, NULL, 3, 40, NULL)
GO
INSERT [dbo].[OurClubs] ([id], [ClubName], [TypeID], [crowdId], [prise], [amountLessons], [meetCount], [Describe]) VALUES (35, N'מפוחית', 600, 1000, NULL, 3, 40, NULL)
GO
INSERT [dbo].[OurClubs] ([id], [ClubName], [TypeID], [crowdId], [prise], [amountLessons], [meetCount], [Describe]) VALUES (36, N'כינור', NULL, NULL, NULL, NULL, NULL, NULL)
GO
INSERT [dbo].[OurClubs] ([id], [ClubName], [TypeID], [crowdId], [prise], [amountLessons], [meetCount], [Describe]) VALUES (37, N'כינור', 600, 2000, NULL, 3, 40, NULL)
GO
INSERT [dbo].[OurClubs] ([id], [ClubName], [TypeID], [crowdId], [prise], [amountLessons], [meetCount], [Describe]) VALUES (38, NULL, NULL, NULL, NULL, NULL, NULL, NULL)
GO
SET IDENTITY_INSERT [dbo].[OurClubs] OFF
GO
SET IDENTITY_INSERT [dbo].[Registration] ON 
GO
INSERT [dbo].[Registration] ([id], [actualClubsId], [enrolleeId], [notesR], [dateR]) VALUES (120, NULL, N'033435678', N'fgfg', NULL)
GO
INSERT [dbo].[Registration] ([id], [actualClubsId], [enrolleeId], [notesR], [dateR]) VALUES (880, 10, N'033435678', NULL, NULL)
GO
INSERT [dbo].[Registration] ([id], [actualClubsId], [enrolleeId], [notesR], [dateR]) VALUES (920, 2, N'033435678', NULL, NULL)
GO
INSERT [dbo].[Registration] ([id], [actualClubsId], [enrolleeId], [notesR], [dateR]) VALUES (950, 13, N'033437427', NULL, NULL)
GO
INSERT [dbo].[Registration] ([id], [actualClubsId], [enrolleeId], [notesR], [dateR]) VALUES (970, 21, N'033437427', NULL, NULL)
GO
INSERT [dbo].[Registration] ([id], [actualClubsId], [enrolleeId], [notesR], [dateR]) VALUES (990, 19, N'210987654', NULL, NULL)
GO
INSERT [dbo].[Registration] ([id], [actualClubsId], [enrolleeId], [notesR], [dateR]) VALUES (1000, 22, N'210987654', NULL, NULL)
GO
INSERT [dbo].[Registration] ([id], [actualClubsId], [enrolleeId], [notesR], [dateR]) VALUES (1010, 23, N'210987654', NULL, NULL)
GO
INSERT [dbo].[Registration] ([id], [actualClubsId], [enrolleeId], [notesR], [dateR]) VALUES (1020, 26, N'210987654', NULL, NULL)
GO
INSERT [dbo].[Registration] ([id], [actualClubsId], [enrolleeId], [notesR], [dateR]) VALUES (1030, 28, N'215812345', NULL, NULL)
GO
INSERT [dbo].[Registration] ([id], [actualClubsId], [enrolleeId], [notesR], [dateR]) VALUES (1040, 30, N'215864364', NULL, NULL)
GO
INSERT [dbo].[Registration] ([id], [actualClubsId], [enrolleeId], [notesR], [dateR]) VALUES (1050, 31, N'215864364', NULL, NULL)
GO
INSERT [dbo].[Registration] ([id], [actualClubsId], [enrolleeId], [notesR], [dateR]) VALUES (1060, 32, N'215898258', NULL, NULL)
GO
INSERT [dbo].[Registration] ([id], [actualClubsId], [enrolleeId], [notesR], [dateR]) VALUES (1070, 33, N'215898258', NULL, NULL)
GO
INSERT [dbo].[Registration] ([id], [actualClubsId], [enrolleeId], [notesR], [dateR]) VALUES (1080, 10, N'215898258', NULL, NULL)
GO
INSERT [dbo].[Registration] ([id], [actualClubsId], [enrolleeId], [notesR], [dateR]) VALUES (1090, 2, N'216123456', NULL, NULL)
GO
INSERT [dbo].[Registration] ([id], [actualClubsId], [enrolleeId], [notesR], [dateR]) VALUES (1100, 13, N'216123456', NULL, NULL)
GO
INSERT [dbo].[Registration] ([id], [actualClubsId], [enrolleeId], [notesR], [dateR]) VALUES (1110, 21, N'216789543', NULL, NULL)
GO
INSERT [dbo].[Registration] ([id], [actualClubsId], [enrolleeId], [notesR], [dateR]) VALUES (1120, 19, N'216789543', NULL, NULL)
GO
INSERT [dbo].[Registration] ([id], [actualClubsId], [enrolleeId], [notesR], [dateR]) VALUES (1130, 22, N'216789543', NULL, NULL)
GO
INSERT [dbo].[Registration] ([id], [actualClubsId], [enrolleeId], [notesR], [dateR]) VALUES (1140, 23, N'216789543', NULL, NULL)
GO
INSERT [dbo].[Registration] ([id], [actualClubsId], [enrolleeId], [notesR], [dateR]) VALUES (1150, 26, N'31458586', NULL, NULL)
GO
INSERT [dbo].[Registration] ([id], [actualClubsId], [enrolleeId], [notesR], [dateR]) VALUES (1160, 28, N'31458586', NULL, NULL)
GO
INSERT [dbo].[Registration] ([id], [actualClubsId], [enrolleeId], [notesR], [dateR]) VALUES (1170, 30, N'59762285', NULL, NULL)
GO
INSERT [dbo].[Registration] ([id], [actualClubsId], [enrolleeId], [notesR], [dateR]) VALUES (1210, NULL, NULL, NULL, NULL)
GO
INSERT [dbo].[Registration] ([id], [actualClubsId], [enrolleeId], [notesR], [dateR]) VALUES (1220, NULL, NULL, NULL, NULL)
GO
INSERT [dbo].[Registration] ([id], [actualClubsId], [enrolleeId], [notesR], [dateR]) VALUES (1230, NULL, NULL, NULL, NULL)
GO
INSERT [dbo].[Registration] ([id], [actualClubsId], [enrolleeId], [notesR], [dateR]) VALUES (1240, NULL, NULL, NULL, NULL)
GO
INSERT [dbo].[Registration] ([id], [actualClubsId], [enrolleeId], [notesR], [dateR]) VALUES (1250, NULL, NULL, NULL, NULL)
GO
INSERT [dbo].[Registration] ([id], [actualClubsId], [enrolleeId], [notesR], [dateR]) VALUES (1260, NULL, NULL, NULL, NULL)
GO
INSERT [dbo].[Registration] ([id], [actualClubsId], [enrolleeId], [notesR], [dateR]) VALUES (1270, NULL, NULL, NULL, NULL)
GO
SET IDENTITY_INSERT [dbo].[Registration] OFF
GO
SET IDENTITY_INSERT [dbo].[typeOfClubs] ON 
GO
INSERT [dbo].[typeOfClubs] ([id], [TypeName]) VALUES (100, N'אומנות ')
GO
INSERT [dbo].[typeOfClubs] ([id], [TypeName]) VALUES (200, N'ספורט')
GO
INSERT [dbo].[typeOfClubs] ([id], [TypeName]) VALUES (300, N'קולינרי')
GO
INSERT [dbo].[typeOfClubs] ([id], [TypeName]) VALUES (400, N'אומנויות הבמה')
GO
INSERT [dbo].[typeOfClubs] ([id], [TypeName]) VALUES (500, N'מחשב')
GO
INSERT [dbo].[typeOfClubs] ([id], [TypeName]) VALUES (600, N'נגינה')
GO
SET IDENTITY_INSERT [dbo].[typeOfClubs] OFF
GO
ALTER TABLE [dbo].[actualClubs]  WITH CHECK ADD  CONSTRAINT [FK__actualClu__ClubI__14270015] FOREIGN KEY([ClubId])
REFERENCES [dbo].[OurClubs] ([id])
GO
ALTER TABLE [dbo].[actualClubs] CHECK CONSTRAINT [FK__actualClu__ClubI__14270015]
GO
ALTER TABLE [dbo].[actualClubs]  WITH CHECK ADD FOREIGN KEY([leaderId])
REFERENCES [dbo].[leader] ([id])
GO
ALTER TABLE [dbo].[enrollees]  WITH CHECK ADD  CONSTRAINT [FK_enrollees_crowds] FOREIGN KEY([crowdId])
REFERENCES [dbo].[crowds] ([id])
GO
ALTER TABLE [dbo].[enrollees] CHECK CONSTRAINT [FK_enrollees_crowds]
GO
ALTER TABLE [dbo].[OurClubs]  WITH CHECK ADD  CONSTRAINT [FK__OurClubs__crowdI__787EE5A0] FOREIGN KEY([crowdId])
REFERENCES [dbo].[crowds] ([id])
GO
ALTER TABLE [dbo].[OurClubs] CHECK CONSTRAINT [FK__OurClubs__crowdI__787EE5A0]
GO
ALTER TABLE [dbo].[OurClubs]  WITH CHECK ADD  CONSTRAINT [FK__OurClubs__TypeID__778AC167] FOREIGN KEY([TypeID])
REFERENCES [dbo].[typeOfClubs] ([id])
GO
ALTER TABLE [dbo].[OurClubs] CHECK CONSTRAINT [FK__OurClubs__TypeID__778AC167]
GO
/****** Object:  StoredProcedure [dbo].[changeDay]    Script Date: 24/03/2025 17:15:27 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE procedure [dbo].[changeDay](@clubid smallint , @day varchar(15), @hour varchar(6)) as
begin
    update actualClubs set [dayC]=@day, [hourC]=@hour where [id]=@clubid
end
GO
/****** Object:  StoredProcedure [dbo].[dell]    Script Date: 24/03/2025 17:15:27 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE procedure [dbo].[dell] (@clubname varchar(15)) as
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
GO
