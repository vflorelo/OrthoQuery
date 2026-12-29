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
$ortho_mode   = $_POST["ortho_mode"];
$ortho_mode   = mysqli_real_escape_string($db_cxn,$ortho_mode);
$species_arr  = explode(",",$species_list);
$num_species  = count($species_arr);
$file_name    = uniqid("orthodump_");
$file_name   .= ".tsv";
$tsv_str      = "orthogroup";
$ortho_q      = "SELECT DISTINCT `orthogroup`";
$limit_str    = "";
if($ortho_mode=="strict"){
	$incl_str = "AND";
	}
else if($ortho_mode=="relaxed"){
	$incl_str = "OR";
	}
foreach ($species_arr as $species){
	$tsv_str .= "\t$species";
	$ortho_q .= ",`$species`" ;
	$limit_str .= " (`$species` IS NOT NULL AND `$species` != \"\" ) $incl_str";
	}
$tsv_str  .= "\n";
$limit_str = rtrim($limit_str,$incl_str);
$ortho_q  .= " FROM `orthogroups_full` WHERE $limit_str ; ";
$ortho_res = mysqli_query($db_cxn,$ortho_q);
$ortho_count = mysqli_num_rows($ortho_res);
$inner_xml_str = "  <num_species>$num_species</num_species>\n";
if( ($ortho_res) && ($ortho_count > 0)){
	$inner_xml_str .= "  <query_str>0</query_str>\n";
	$inner_xml_str .= "  <ortho_count>$ortho_count</ortho_count>\n";
	$inner_xml_str .= "  <file_name>$file_name</file_name>\n";
	foreach($ortho_res as $ortho_row ){
		$tsv_str .= implode("\t",$ortho_row);
		$tsv_str .= "\n";
		}
	file_put_contents($file_name,$tsv_str);
	}
else if( ($ortho_res) && ($ortho_count == 0)){
	$inner_xml_str .= "  <query_str>1</query_str>\n";
	$inner_xml_str .= "  <ortho_count>$ortho_count</ortho_count>\n";
	}
else{
	$inner_xml_str .= "  <query_str>2</query_str>\n";
	}
$xml_str = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n".
           "<orthogroups>\n".
		   #"<query>$ortho_q</query>\n".
           "$inner_xml_str".
           "</orthogroups>\n";
print $xml_str;
?>