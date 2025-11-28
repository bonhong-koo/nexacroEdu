<!-- 1. Designating a Java library -->
<%@ page import = "java.util.*" %>
<%@ page import = "java.sql.*" %>
<%@ page import="java.io.*" %>
<%@ page import="com.nexacro.java.xapi.data.*" %>
<%@ page import="com.nexacro.java.xapi.tx.*" %>
<!-- 2. Defining a MIME type -->
<%@ page contentType="text/xml; charset=UTF-8" %>

<%
/** 3. Creating a basic object of Nexacro Platform **/
PlatformData pdata = new PlatformData();

/**  5.1 Processing ErrorCode and ErrorMsg **/ 
int nErrorCode = 0;
String strErrorMsg = "START";
	
/************************* JDBC Connection ***********************/
Connection conn = null;
Statement stmt = null;
ResultSet rs = null;
String D_SQL = null;
String DD_SQL = null;
String I_SQL = null;
String U_SQL = null;
	
Class.forName("oracle.jdbc.driver.OracleDriver");
conn = DriverManager.getConnection("jdbc:oracle:thin:@localhost:1521:XE","scott","1234");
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

DataSet ds = pdata.getDataSet("dsemp"); 
String empCd = "";
String value = "";
String code = "";
String familyName = "";
String childeatra = "";
String oldeatra = "";
int decount = ds.getRemovedRowCount();  
System.out.println(ds.getRowCount());
System.out.println("cnt :" + decount);

try {
	
	 if (decount > 0) {
         for(int i = 0; i < decount; i ++) {
        	 
        	String  deleteempCd = ds.getRemovedData(i, "empCd").toString();
        	String  deletcode = ds.getRemovedData(i, "code").toString();
            System.out.println("decodnetett :" + decount);
            D_SQL = "delete from familyinfo_t where empcd= '"+ deleteempCd  + "' and relacd='"+ deletcode +"'"; 
            DD_SQL = "delete from empfamily_t where empcd='"+ deleteempCd  + "' and relacd='"+ deletcode +"'";   
           
                if(stmt.executeUpdate(D_SQL) == 1  ){
                	 stmt.executeUpdate(DD_SQL);
                }
               
				
           }
                
      }
      else{ 
	
	  for(int i=0; i < ds.getRowCount();i++){	
		  
		   empCd = ds.getString(i, "empCd");
           value = ds.getString(i, "value");
    	   code = ds.getString(i, "code");
    	   familyName = ds.getString(i, "familyName");
    	   childeatra = ds.getString(i, "childeatra");
    	   oldeatra = ds.getString(i, "oldeatra");
    	 
		  
		if(ds.getRowType(i) == 1){
		    I_SQL = "insert all into familyinfo_t values('"+ empCd  +"','"+ code  +"','"+ familyName +"')  into empfamily_t values('"+ empCd  +"','"+ code  +"','"+ childeatra +"','"+ oldeatra +"') select * from dual";
		}
		else if(ds.getRowType(i) == 2){
			U_SQL = "update familyinfo_t set  familyname= '"+ familyName + "'  where relacd = '"+ code +"' and empcd='"+ empCd + "'";
			
		}
		
		stmt.executeUpdate(I_SQL);
		stmt.executeUpdate(U_SQL);
		
		 }
	
    }	
		

		   
		
		
	
		
		/**  5.2 Setting ErrorCode and ErrorMsg for success **/
		nErrorCode = 0;
		strErrorMsg = "SUCC";
	
	} catch (SQLException e) {
		/**  5.3 Setting ErrorCode and ErrorMsg for failure **/
		nErrorCode = -1;
		strErrorMsg = e.getMessage();
		System.out.println("ERROR : " + strErrorMsg);		
	}


/******** JDBC Close *******/
if ( stmt != null ) try { stmt.close(); } catch (Exception e) {}
if ( conn != null ) try { conn.close(); } catch (Exception e) {}

	
/**  5.4 Saving ErrorCode and ErrorMsg to send them to the client **/
PlatformData senddata = new PlatformData();
VariableList varList = senddata.getVariableList();
varList.add("ErrorCode", nErrorCode);
varList.add("ErrorMsg", strErrorMsg);

/**  6. Sending result data to the client **/
HttpPlatformResponse res = new HttpPlatformResponse(response,
PlatformType.CONTENT_TYPE_XML,"UTF-8");
res.setData(senddata);
res.sendData();

%>
