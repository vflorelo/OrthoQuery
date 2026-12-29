<?php
error_reporting(E_ALL);
ini_set('display_errors', TRUE);
ini_set('display_startup_errors', TRUE);
$db_host        = "localhost";
$db_user        = "dummy";
$db_pass        = "";
$db_name        = "orthoquery";
$db_cxn         = mysqli_connect($db_host,$db_user,$db_pass,$db_name);
mysqli_set_charset($db_cxn, "utf8");
$species_list   = $_POST["species_list"];
$species_list   = mysqli_real_escape_string($db_cxn,$species_list);
$ortho_mode     = $_POST["ortho_mode"];
$ortho_mode     = mysqli_real_escape_string($db_cxn,$ortho_mode);
$species_arr    = explode(",",$species_list);
$species_count  = count($species_arr);
$accession_list = $_POST["accession_list"];
$accession_list = mysqli_real_escape_string($db_cxn,$accession_list);
$accession_arr  = explode(",",$accession_list);
$inner_acc_str  = "";
$inner_sp_str   = "";
foreach($accession_arr as $accession){
    $inner_acc_str .= "\"$accession\"," ;
    }
$inner_acc_str    = rtrim($inner_acc_str, ",");

foreach($species_arr as $species){
    $inner_sp_str .= "\"$species\"," ;
    }
$inner_sp_str    = rtrim($inner_sp_str, ",");

if($ortho_mode=="strict"){
	$ortho_q = "SELECT `$db_name`.`orthogroup`, GROUP_CONCAT(DISTINCT `$db_name`.`accession` ORDER BY `$db_name`.`accession` SEPARATOR ',') AS `accession` FROM `orthoquery` `$db_name` JOIN ( SELECT DISTINCT `orthogroup` FROM `orthoquery` WHERE `accession` IN ($inner_acc_str) ) AS acc_ogs ON `$db_name`.`orthogroup` = acc_ogs.`orthogroup` WHERE `$db_name`.`species` IN ($inner_sp_str) GROUP BY `$db_name`.`orthogroup` HAVING COUNT(DISTINCT `$db_name`.`species`) = $species_count ORDER BY `$db_name`.`orthogroup` ASC;";
    }
else if($ortho_mode=="relaxed"){
    $ortho_q = "SELECT DISTINCT `orthogroup`,`accession` FROM `orthoquery` WHERE `accession` IN ($inner_acc_str) AND `species` IN ($inner_sp_str) ORDER BY `orthogroup` ASC ;";
    }
$ortho_res      = mysqli_query($db_cxn,$ortho_q);
$ortho_num      = mysqli_num_rows($ortho_res);
$inner_xml_str  = "" ;
if( $ortho_num >=1){
	$inner_xml_str .= "  <query_str>0</query_str>\n";
	foreach($ortho_res as $ortho_hit){
		$orthogroup     = $ortho_hit["orthogroup"];
		$accession      = $ortho_hit["accession"];
		$inner_xml_str .=	"  <entry>\n".
							"    <orthogroup>$orthogroup</orthogroup>\n".
							"    <accession>$accession</accession>\n".
							"  </entry>\n";
		}
	}
else{
	$inner_xml_str .= "  <query_str>1</query_str>\n";
	}
$xml_str =	"<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n".
			"<orthogroups>\n".
			"<accession_list>$accession_list</accession_list>\n".
			"$inner_xml_str".
			"</orthogroups>\n";
print $xml_str;
?>
