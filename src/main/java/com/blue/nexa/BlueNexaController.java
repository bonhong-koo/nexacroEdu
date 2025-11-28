package com.blue.nexa;

import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;

@Controller
public class BlueNexaController {
	
	@RequestMapping("search")
	public String empSearch() {
		System.out.println("controller :: search");
		return "search";
	}
	
	@RequestMapping("save")
	public String empSave() {
		System.out.println("controller :: save");
		return "save";
	}
	
	@RequestMapping("exam2")
	public String exam2() {
		System.out.println("controller :: exam2");
		return "exam2";
	}
	
	@RequestMapping("familysearch")
	public String familysearch() {
		System.out.println("controller :: yearsearch");
		return "familysearch";
	}

	@RequestMapping("familyonload")
	public String familyonload() {
		System.out.println("controller :: yearsearch");
		return "familyonload";
	}
	
	@RequestMapping("familysave")
	public String familysave() {
		System.out.println("controller :: yearsearch");
		return "familysave";
	}
	
	
}
