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
	
Class.forName("oracle.jdbc.driver.OracleDriver");
conn = DriverManager.getConnection("jdbc:oracle:thin:@localhost:1521:XE","scott","1234");
stmt = conn.createStatement();	
	try {
		
	
		String SQL = "SELECT t1.empcd, t1.empnm, t2.year, t3.basics, t3.allowance, t3.basics+t3.allowance AS salary FROM empbasics_t t1, empannual t2, yearanallnco_t t3 WHERE t1.empcd = t2.empcd AND t2.year = t3.year";
		rs = stmt.executeQuery(SQL);

	
		DataSet ds = new DataSet("ds_exam2");
		ds.addColumn("empcd",    DataTypes.STRING, 4);
		ds.addColumn("empnm",    DataTypes.STRING, 4);
		ds.addColumn("year", DataTypes.STRING, 2);
		ds.addColumn("basics", DataTypes.INT, 30);
		ds.addColumn("allowance", DataTypes.INT, 30);
		ds.addColumn("salary", DataTypes.INT, 30);
			
		int row = 0;
		
		while(rs.next())
		{
			row = ds.newRow();
			ds.set(row,"empcd",rs.getString("empcd"));
			ds.set(row,"empnm",rs.getString("empnm"));
			ds.set(row,"year",rs.getString("year"));
			ds.set(row,"basics",rs.getString("basics"));
			ds.set(row,"allowance",rs.getString("allowance"));
			ds.set(row,"salary",rs.getString("salary"));
		}
	
		pdata.addDataSet(ds);
			
		
		nErrorCode = 0;
		strErrorMsg = "SUCCESS";
	} catch (SQLException e) {
		nErrorCode = -1;
		strErrorMsg = e.getMessage();
	}
	

if ( stmt != null ) try { stmt.close(); } catch (Exception e) {}
if ( conn != null ) try { conn.close(); } catch (Exception e) {}

PlatformData senddata = new PlatformData();
VariableList varList = senddata.getVariableList();
varList.add("code", nErrorCode);
varList.add("message", strErrorMsg);

HttpPlatformResponse res = new HttpPlatformResponse(response,PlatformType.CONTENT_TYPE_XML,"UTF-8");
System.out.println("pdate::" + pdata.saveXml());
res.setData(pdata);
res.sendData();

%>
