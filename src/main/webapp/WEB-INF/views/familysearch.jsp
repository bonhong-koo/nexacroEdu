<!-- 1. Designating a Java library -->
<%@ page import = "java.util.*" %>
<%@ page import = "java.sql.*" %>
<%@ page import="java.io.*" %>
<%@ page import="com.nexacro.java.xapi.data.*" %>
<%@ page import="com.nexacro.java.xapi.tx.*" %>

<!-- 2. Defining a MIME type -->
<%@ page contentType="text/xml; charset=UTF-8" %>

<%

PlatformData pdata = new PlatformData();


int nErrorCode = 0;
String strErrorMsg = "START";
	

Connection conn = null;
Statement stmt = null;
ResultSet rs = null;

String family = request.getParameter("family");

	
Class.forName("oracle.jdbc.driver.OracleDriver");
conn = DriverManager.getConnection("jdbc:oracle:thin:@localhost:1521:XE","scott","1234");
stmt = conn.createStatement();	
	
	try {
		
	
		String SQL = "select a.empcd,a.empnm,b.code,b.value,decode(c.relacd,1,a.empnm,d.familyname) familyname,c.childeatra,c.oldeatra from empbasics_t a,(select value,code from comcd_t where div='rela')b,empfamily_t c,familyinfo_t d where a.empcd=c.empcd and c.empcd=d.empcd(+) and c.relacd=d.relacd(+) and c.relacd=b.code and a.empcd='"+ family +"'";

		
		rs = stmt.executeQuery(SQL);

	
		System.out.println("dsCount::" + rs.getRow());
		DataSet ds = new DataSet("ddEmp");
			
		ds.addColumn("empCd",    DataTypes.STRING, 4);
		ds.addColumn("empNm",    DataTypes.STRING, 20);
		ds.addColumn("code",    DataTypes.STRING, 2);
		ds.addColumn("value",    DataTypes.STRING, 20);
		ds.addColumn("familyName",    DataTypes.STRING, 20);
		ds.addColumn("childeatra",    DataTypes.STRING, 2);
		ds.addColumn("oldeatra",    DataTypes.STRING, 4);
		
	
		
			
		int row = 0;
		
		while(rs.next())
		{
			row = ds.newRow();
			ds.set(row,"empCd",rs.getString("empCd"));
			ds.set(row,"empNm",rs.getString("empNm"));
			ds.set(row,"code",rs.getString("code"));
			ds.set(row,"value",rs.getString("value"));
			ds.set(row,"familyName",rs.getString("familyName"));
			ds.set(row,"childeatra",rs.getString("childeatra"));
			ds.set(row,"oldeatra",rs.getString("oldeatra"));
		
		}
	
		System.out.println("dsCount_1::" + ds.getRowCount());
		pdata.addDataSet(ds);
			
		
		nErrorCode = 0;
		strErrorMsg = "SUCC";
	} catch (SQLException e) {
		
		nErrorCode = -1;
		strErrorMsg = e.getMessage();
	}
	

if ( stmt != null ) try { stmt.close(); } catch (Exception e) {}
if ( conn != null ) try { conn.close(); } catch (Exception e) {}

PlatformData senddata = new PlatformData();
VariableList varList = senddata.getVariableList();
varList.add("ErrorCode", nErrorCode);
varList.add("ErrorMsg", strErrorMsg);



HttpPlatformResponse res = new HttpPlatformResponse(response,
PlatformType.CONTENT_TYPE_XML,"UTF-8");
System.out.println("pdate::" + pdata.saveXml());
res.setData(pdata);
res.sendData();

%>
