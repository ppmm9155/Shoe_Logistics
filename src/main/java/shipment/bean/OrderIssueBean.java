package shipment.bean;

import java.sql.Timestamp;

public class OrderIssueBean {

    private long issue_id;
    private long po_id;
    private String issue_type;
    private String title;
    private String reported_by;
    private String description;
    private String issue_status;
    private Timestamp detected_at;
    private String resolved_by;
    private String resolution;
    private Timestamp resolved_at;
	public long getIssue_id() {
		return issue_id;
	}
	public void setIssue_id(long issue_id) {
		this.issue_id = issue_id;
	}
	public long getPo_id() {
		return po_id;
	}
	public void setPo_id(long po_id) {
		this.po_id = po_id;
	}
	public String getIssue_type() {
		return issue_type;
	}
	public void setIssue_type(String issue_type) {
		this.issue_type = issue_type;
	}
	public String getTitle() {
		return title;
	}
	public void setTitle(String title) {
		this.title = title;
	}
	public String getReported_by() {
		return reported_by;
	}
	public void setReported_by(String reported_by) {
		this.reported_by = reported_by;
	}
	public String getDescription() {
		return description;
	}
	public void setDescription(String description) {
		this.description = description;
	}
	public String getIssue_status() {
		return issue_status;
	}
	public void setIssue_status(String issue_status) {
		this.issue_status = issue_status;
	}
	public Timestamp getDetected_at() {
		return detected_at;
	}
	public void setDetected_at(Timestamp detected_at) {
		this.detected_at = detected_at;
	}
	public String getResolved_by() {
		return resolved_by;
	}
	public void setResolved_by(String resolved_by) {
		this.resolved_by = resolved_by;
	}
	public String getResolution() {
		return resolution;
	}
	public void setResolution(String resolution) {
		this.resolution = resolution;
	}
	public Timestamp getResolved_at() {
		return resolved_at;
	}
	public void setResolved_at(Timestamp resolved_at) {
		this.resolved_at = resolved_at;
	}

}