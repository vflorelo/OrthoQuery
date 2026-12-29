<?php
error_reporting(E_ALL);
ini_set('display_errors', TRUE);
ini_set('display_startup_errors', TRUE);
$db_host      = "localhost";
$db_user      = "dummy";
$db_pass      = "";
$db_name      = "orthoquery";
$db_cxn       = mysqli_connect($db_host,$db_user,$db_pass,$db_name);
mysqli_set_charset($db_cxn, "utf8");
$species_list = $_POST["species_list"];
$species_list = mysqli_real_escape_string($db_cxn,$species_list);
$orthogroup   = $_POST["orthogroup"];
$orthogroup   = mysqli_real_escape_string($db_cxn,$orthogroup);
$species_arr  = explode(",",$species_list);
$num_species  = count($species_arr);
$inner_xml_str = "  <orthogroup>$orthogroup</orthogroup>\n".
                 "  <num_species>$num_species</num_species>\n";
$inner_q_str = "";
foreach($species_arr as $species){
    $inner_q_str .= "\"$species\"," ;
    }
$inner_q_str = rtrim($inner_q_str, ",");
$info_q = "SELECT DISTINCT `accession`,`location`,`domains`,`species` FROM `orthoquery` WHERE `orthogroup` = \"$orthogroup\" AND `species` IN ($inner_q_str) ORDER BY `species` ASC ;";
$info_res = mysqli_query($db_cxn,$info_q);
$info_num = mysqli_num_rows($info_res);
if($info_num >= 1 ){
	$query_str = "0" ;
	$info_arr = mysqli_fetch_all($info_res, MYSQLI_ASSOC);
	foreach ($info_arr as $info) {
		$accession		= $info["accession"];
		$species		= $info["species"];
		$location		= $info["location"];
		$domains		= $info["domains"];
		$inner_xml_str .=	"  <entry>\n".
							"    <accession>$accession</accession>\n".
							"    <species>$species</species>\n".
							"    <location>$location</location>\n".
							"    <domains>$domains</domains>\n".
							"  </entry>\n";
		}
	}
else{
	$query_str = "0" ;
	}
$xml_str =	"<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n".
			"<og_info>\n".
			"  <query_str>$query_str</query_str>\n".
			"$inner_xml_str".
			"</og_info>\n";
print $xml_str;
?>