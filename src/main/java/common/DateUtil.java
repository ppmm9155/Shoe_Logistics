package common;

import java.text.SimpleDateFormat;
import java.util.Date;

// 날짜 및 시간 표시
public class DateUtil {

    private DateUtil() {
    }

    public static String date(Date date) {

        if(date == null){
            return "-";
        }

        return new SimpleDateFormat("yyyy-MM-dd").format(date);
    }//date

    public static String dateTime(Date date) {

        if(date == null){
            return "-";
        }

        return new SimpleDateFormat("yyyy-MM-dd HH:mm:ss").format(date);
    }//dateTime
}
