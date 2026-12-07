package user.bean;

import java.sql.Date;
import java.sql.Timestamp;

public class InquiryBean {

    private long inquiry_id;
    private String user_id;
    private String title;
    private String content;
    private String status;
    private Timestamp created_at;
    private String answer;
    private String answered_by;
    private Date answered_at;
    
    // JOIN 결과를 저장하기 위한 필드
    private String name;
    private int permission;
    

    public String getName() {
		return name;
	}

	public void setName(String name) {
		this.name = name;
	}

	public int getPermission() {
		return permission;
	}

	public void setPermission(int permission) {
		this.permission = permission;
	}

	public long getInquiry_id() {
        return inquiry_id;
    }

    public void setInquiry_id(long inquiry_id) {
        this.inquiry_id = inquiry_id;
    }

    public String getUser_id() {
        return user_id;
    }

    public void setUser_id(String user_id) {
        this.user_id = user_id;
    }

    public String getTitle() {
        return title;
    }

    public void setTitle(String title) {
        this.title = title;
    }

    public String getContent() {
        return content;
    }

    public void setContent(String content) {
        this.content = content;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public Timestamp getCreated_at() {
        return created_at;
    }

    public void setCreated_at(Timestamp created_at) {
        this.created_at = created_at;
    }

    public String getAnswer() {
        return answer;
    }

    public void setAnswer(String answer) {
        this.answer = answer;
    }

    public String getAnswered_by() {
        return answered_by;
    }

    public void setAnswered_by(String answered_by) {
        this.answered_by = answered_by;
    }

    public Date getAnswered_at() {
        return answered_at;
    }

    public void setAnswered_at(Date date) {
        this.answered_at = date;
    }
}