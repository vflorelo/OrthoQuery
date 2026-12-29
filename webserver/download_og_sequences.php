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
$seq_q = "SELECT DISTINCT `accession`,`sequence`,`species` FROM `orthoquery` WHERE `orthogroup` = \"$orthogroup\" AND `species` IN ($inner_q_str) ORDER BY `species` ASC ;";
$seq_res = mysqli_query($db_cxn,$seq_q);
$seq_num = mysqli_num_rows($seq_res);
if($seq_num >= 1 ){
	$query_str = "0" ;
	$seq_arr = mysqli_fetch_all($seq_res, MYSQLI_ASSOC);
	foreach ($seq_arr as $seq) {
		$accession		= $seq["accession"];
		$sequence		= $seq["sequence"];
		$inner_xml_str .=	"  <entry>\n".
							"    <accession>$accession</accession>\n".
							"    <sequence>$sequence</sequence>\n".
							"  </entry>\n";
		}
	}
else{
	$query_str = "0" ;
	}
$xml_str =	"<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n".
			"<og_sequences>\n".
			"  <query_str>$query_str</query_str>\n".
			"$inner_xml_str".
			"</og_sequences>\n";
print $xml_str;
?>