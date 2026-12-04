package common;

import java.sql.Connection;
import java.sql.SQLException;

import javax.naming.Context;
import javax.naming.InitialContext;
import javax.sql.DataSource;

public class DBConnection {

    private static DBConnection dbConn;
    private DataSource ds;

    //싱글톤
    //synchronized 동시접속자 접근시 싱글톤 객체의 중복 생성 방지
    public static synchronized DBConnection getInstance() {
        if (dbConn == null) {
            dbConn = new DBConnection();
        }
        return dbConn;
    }
    
    private DBConnection() {
        try {
            // DBCP 설정
            Context initContext = new InitialContext();
            Context envContext = (Context) initContext.lookup("java:comp/env");
            ds = (DataSource) envContext.lookup("jdbc/OracleDB");

        } catch (Exception e) {
        	throw new IllegalStateException("DBCP 초기화 실패", e);
        }
    }

    //DB계정접속용 함수
    public Connection getConnection() throws SQLException {
        return ds.getConnection();
    }
    
    
}