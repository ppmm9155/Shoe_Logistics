/**
 * 
 */

function checkRequired(input,label) {
	if(input.value.trim() =="") {
		alert(label+'을(를) 입력하세요');
		input.focus();
		return false;
	}
	return true;
}

function checkMaxLength(input,label,max) {
	if(input.value.trim().length>max) { 
		alert(label+'은 최대 '+max+'만큼 입력하세요');
		return false;
	}
	
	return true;
}

// 숫자만 허용 (문자, 특수문자, 공백 X)
function checkNumber(input, label) {
    var value = input.value.trim();

    if (!/^[0-9]+$/.test(value)) {
        alert(label + '은(는) 숫자만 입력하세요');
        input.focus();
        return false;
    }
    return true;
}

// 문자(영문, 한글)만 허용 (숫자, 특수문자, 공백 X)
function checkNotNumber(input, label) {
    var value = input.value.trim();

    if (!/^[a-zA-Z가-힣]+$/.test(value)) {
        alert(label + '은(는) 영문 또는 한글만 입력하세요');
        input.focus();
        return false;
    }
    return true;
}

function optionCheck(input,label) {
	var value = input.value;
	
	if(value == 'null' || value == '') {
		alert(label+'을(를) 선택하세요');
		return false;
	}
	
	return true;
}

function biggerThanZero(input, label) {
    var value = Number(input.value.trim());

    if (isNaN(value) || value <= 0) {
        alert(label + '에 0보다 큰 수를 입력하세요');
        input.focus();
        return false;
    }
    return true;
}

function biggerThanZero(input, label) {
    var value = Number(input.value.trim());
    if (isNaN(value) || value <= 0) {
        alert(label + '에 0보다 큰 수를 입력하세요');
        input.focus();
        return false;
    }
    return true;
}

// 이메일 형식 검사
function checkEmail(input, label) {
    if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(input.value.trim())) {
        alert(label + ' 형식이 올바르지 않습니다');
        input.focus();
        return false;
    }
    return true;
}

// 휴대폰 번호 형식 검사
function checkPhone(input, label) {
    if (!/^01[0-9]-?[0-9]{3,4}-?[0-9]{4}$/.test(input.value.trim())) {
        alert(label + ' 형식이 올바르지 않습니다 (예: 010-1234-5678)');
        input.focus();
        return false;
    }
    return true;
}




//계정 권한 검사 코드



