<!-- 1. Designating a Java library -->
<%@ page import="java.util.*"%>
<%@ page import="java.sql.*"%>
<%@ page import="java.io.*"%>
<%@ page import="com.nexacro.java.xapi.data.*"%>
<%@ page import="com.nexacro.java.xapi.tx.*"%>
<!-- 2. Defining a MIME type -->
<%@ page contentType="text/xml; charset=UTF-8"%>

<%
/** 3. Creating a basic object of Nexacro Platform **/
PlatformData pdata = new PlatformData();

/**  5.1 Processing ErrorCode and ErrorMsg **/
int code = 0;
String message = "START";

/************************* JDBC Connection ***********************/
Connection conn = null;
Statement stmt = null;
ResultSet rs = null;
String D_SQL = null;
String DD_SQL = null;
String I_SQL = null;
String U_SQL = null;

Class.forName("oracle.jdbc.driver.OracleDriver");
conn = DriverManager.getConnection("jdbc:oracle:thin:@localhost:1521:XE", "scott", "1234");
stmt = conn.createStatement();

/** 4. Receiving a request from the client **/
//create HttpPlatformRequest for receive data from client
HttpPlatformRequest req = new HttpPlatformRequest(request);
req.receiveData();
pdata = req.getData();

// String empCd = request.getParameter("empCd");
// String value = request.getParameter("value");
// String code = request.getParameter("code");
// String familyName = request.getParameter("familyName");
// String childeatra = request.getParameter("childeatra");
// String oldeatra = request.getParameter("oldeatra");

DataSet ds = pdata.getDataSet("ds_emp");
String empcd = "";
String empnm = "";
String empzipcd = "";
String value = "";

// DataSet에 삭제된 행의 개수
int decount = ds.getRemovedRowCount();

try {

	// 삭제된 행이 있으면 데이터 삭제
	if (decount > 0) {
		for (int i = 0; i < decount; i++) {

	String deletedEmpcd = ds.getRemovedData(i, "empcd").toString();
	//String  deletedCode = ds.getRemovedData(i, "empzipcd").toString();
	D_SQL = "delete from empbasics_t where empcd= '" + deletedEmpcd + "'";
	stmt.executeUpdate(D_SQL);

	//다른 사원과 중복될 수 있기 때문에 삭제하지 않음
	//DD_SQL = "delete from comcd__t where code='"+ deletedCode  + "' and relacd='zip'";   

	//삭제 
	/* if(stmt.executeUpdate(D_SQL) == 1  ){
		 stmt.executeUpdate(DD_SQL);
	} */

		}
	}

	for (int i = 0; i < ds.getRowCount(); i++) {

		empcd = ds.getString(i, "empcd");
		empnm = ds.getString(i, "empnm");
		empzipcd = ds.getString(i, "empzipcd");
		value = ds.getString(i, "value");

		//중복
		if (ds.getRowType(i) == 1) {
			I_SQL = "insert into empbasics_t values('" + empcd + "','" + empnm + "','" + empzipcd + "')";
			stmt.executeUpdate(I_SQL);
		} else if (ds.getRowType(i) == 2) {
			U_SQL = "update empbasics_t set  empnm = '" + empnm + "', empzipcd = '" + empzipcd + "'  where empcd='"
			+ empcd + "'";
			stmt.executeUpdate(U_SQL);

		}

		
		

	}

	/**  5.2 Setting ErrorCode and ErrorMsg for success **/
	code = 1;
	message = "success";

} catch (SQLException e) {
	/**  5.3 Setting ErrorCode and ErrorMsg for failure **/
	code = -1;
	message = e.getMessage();
}

/******** JDBC Close *******/
if (stmt != null)
	try {
		stmt.close();
	} catch (Exception e) {
	}
if (conn != null)
	try {
		conn.close();
	} catch (Exception e) {
	}

/**  5.4 Saving ErrorCode and ErrorMsg to send them to the client **/
PlatformData senddata = new PlatformData();
VariableList varList = senddata.getVariableList();
varList.add("code", code);
varList.add("message", message);

/**  6. Sending result data to the client **/
HttpPlatformResponse res = new HttpPlatformResponse(response, PlatformType.CONTENT_TYPE_XML, "UTF-8");
res.setData(senddata);
res.sendData();
%>
