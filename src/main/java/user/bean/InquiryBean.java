package user.bean;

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
    private Timestamp answered_at;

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

    public Timestamp getAnswered_at() {
        return answered_at;
    }

    public void setAnswered_at(Timestamp answered_at) {
        this.answered_at = answered_at;
    }
}