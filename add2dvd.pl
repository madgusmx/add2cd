#!/usr/bin/perl
#########################################################################
#Autor		:Gustavo Guillermo Pérez
#Email		:gustavo@compunauta.com,gus_est_prgms@yahoo.com
#XTRAS		:Ernesto Varela
#Lic.		:GNU
#Url		:http://www.compunauta.com/
#Url2		:http://www.compunauta.com/forums/linux/
#dvdrecord	:dvdrecord 1.11a28 (i686-suse-linux) Copyright (C) 1995-2002 J÷rg Schilling
#mkisofs	:mkisofs 1.15a27 (i686-suse-linux)
#Descripción	:Agrega datos a un CDR o CDRW en modo multisesión
$VERSION="2.0-26-01-2004";
#########################################################################
#########################  SETUP DEFAULTS  ##############################
$CDR_DEVICE="0,0,0"; 	#DISPOSITIVO SCSI, BUSCARLO CON:dvdrecord -scanbus
$CDR_SPEED="52";	#MAXIMA VELOCIDAD, SI EL SISTEMA SE ENLENTECE, BAJAR
$CDR_FIFOSIZE="30m";	#TAMAÑO DEL BUFFER, NO SE PUEDE MAS DE 30M
$FOLLOW="";		#PONER "-f" SI SE DESEA QUE SE PERSIGAN ENLACES
$FILES="";		#PONER UN DIRECTORIO POR DEFECTO Ej: "\"/home\""
$CXTRAS="";		#NO USAR!!!! ES PARA LA DETECCION DE MULTISESION
$MXTRAS="";		#NO USAR!!!! ES PARA LA DETECCION DE MULTISESION
$EJECT="-eject";	#PONER "-eject" PARA EXPULSAR EL CD, OBLIGATORIO!
$ERASE="off";		#NO USAR!!!! ES PARA  BORRAR EN VEZ DE GRABAR
$DUMMY="";		#SOLO PARA DEBUG, EN CASO DE REPROGRAMACION
$DVDRECORD="/usr/local/bin/dvdrecord";
$TMPISODIR="/d/tmp";
#########################################################################
$CDR_FLAGS="-multi -dao $EJECT $DUMMY -v -data";
			#FLAGS PARA dvdrecord, NO MODIFICAR!!!!
#########################################################################
#$CDR_XTRAS="";
$CDR_XTRAS="driveropts=burnfree"; 
			#FLAGS EXTRAS PARA USO GENERAL VER:add2cd --help
#########################################################################
$MKF_XTRAS="-graft-points";
			#FLAGS EXTRAS PARA USO GENERAL VER:add2cd --help
#########################################################################
$DEBUG="off";		#ENSEÑA LA LINEA DE dvdrecord ANTES DE EJECUTARLA
$CDR_SIZE="4500";	#TAMAÑO POR DEFECTO DADO CASOS MUY ESPECIALES
$CDR_MIN="DVD";		#TAMAÑO POR DEFECTO DADO CASOS MUY ESPECIALES
#########################################################################
######################### ARGUMENTOS DE ENTRADA #########################
system("clear");
print "add2cd Ver $VERSION\nAutor: Gustavo Pérez gustavo\@compunauta.com www.compunauta.com/forums/linux\n";
if (@ARGV[0] eq "") {usage();}
foreach(@ARGV){
    $l=$_;
    #print "$l\n";
    $flag="off";
    if($l eq "--help"){usage();}
    if($l=~/(.*)=(.*)/i){
	#print "\$1:$1\n\$2:$2\n";
	$param=$1;$arg=$2;
	if ($param eq "--speed"){$CDR_SPEED=$arg;$flag="on";} 
	if ($param eq "--dev"){$CDR_DEVICE=$arg;$flag="on";}
	if ($param eq "--fs"){$CDR_FIFOSIZE=$arg;$flag="on";}
	if ($param eq "--f"){if ($arg eq "on"){$FOLLOW="-f";}
			   if ($arg eq "off"){$FOLLOW="";}
			    $flag="on";}
	if ($param eq "--cdxtras"){$CDR_XTRAS="$CDR_XTRAS $arg";$flag="on";}
	if ($param eq "--mkxtras"){$MKF_XTRAS="$MKF_XTRAS $arg";$flag="on";}
	if ($param eq "--debug"){$DEBUG=$arg;$flag="on";}
	if ($param eq "--erase"){$ERASE=$arg;$flag="on";}
    }#end argv
    if ($flag eq "off"){$FILES="$FILES\"$l\" ";}
}#
#########################################################################
###################  CHEQUEOS DE ESPACIO Y DISCO  #######################
$CDR_SPEED=getSpeed($CDR_SPEED);
$CDSTAT=`$DVDRECORD dev=$CDR_DEVICE -msinfo 2>/dev/null`;
chomp $CDSTAT;
if ($ERASE eq "on"){print("Mode	: Borrando disco REGRABABLE\n\n\n");
		    system("sleep 4");
		    system("$DVDRECORD dev=$CDR_DEVICE -v speed=$CDR_SPEED blank=fast $CDR_XTRAS $EJECT");
		    exit(0);
		    }
if ($CDSTAT ne "") {print("Mode	: Continuando CD multisesión\n"); 
    $MXTRAS="-M $CDR_DEVICE";$CXTRAS="-C $CDSTAT";}
else {
    if (getToc() eq "on"){print "Inserte un disco válido\n"; exit(1);}
    print ("Mode	: Iniciando CD multisesión\n");}
$CDR_CMDLINE="mkisofs -J -l -L -r $MKF_XTRAS $FOLLOW $MXTRAS $CXTRAS -gui $FILES > $TMPISODIR/tmpraw.iso ; $DVDRECORD dev=$CDR_DEVICE fs=$CDR_FIFOSIZE speed=$CDR_SPEED $CDR_XTRAS $CDR_FLAGS $TMPISODIR/tmpraw.iso";
$MKI_CMDLINE="mkisofs -o /dev/null -J -l -L -r $MKF_XTRAS $FOLLOW $MXTRAS $CXTRAS -gui $FILES 2>&1";
checkSize($MKI_CMDLINE);
print "\n\n\n";

if ($DEBUG eq "on"){
    print("Datos: $FILES\n");
    print("$CDR_CMDLINE\n\n");
}
#########################################################################
########################### GRABAR EL CD ################################
system("sleep 4");
system("$CDR_CMDLINE");
########################## FIN DEL SCRIPT ###############################



#########################################################################
#
# SUBRUTINAS PARA LA DETECCION Y CREADO DE IMAGENES
#
########################################################################

#SUBRUTINA DE MODO DE USO
sub usage {
    print ("Modo de uso: add2cd [opción=valor] files dirs\n");
    print ("\t--speed=4\t\t\tVelocidad\n");
    print ("\t--dev=0,0,0\t\tDispositivo SCSI\n");
    print ("\t--fs=30m   \t\tTAMAÑO DEL BUFFER\n");
    print ("\t--f=on     \t\tFollow SymLinks\n");
    print ("\t--erase=on     \t\tBorra regrabables\n");
    print ("\t--cdxtras=-dummy\t\tdvdrecord EXTRAS\n");
    print ("\t--mkxtras=-f\t\tMKISOFS EXTRAS\n");
    print ("\t--debug=on\t\tDEBUG, IMPRIME LA SALIDA\n");
    print ("\n\nej: add2cd /home/gus/bin\n");
    print ("agrega al cd el contenido de un directorio (/bin)\n\n");
    print ("ej: add2cd /home/gus/bin /compartir/publicar.html\n");
    print ("agrega al cd el contenido de un directorio (/bin) y un archivo (publicar.html)\n\n");
    print ("ej: add2cd bin/=/home/gus/bin\n");
    print ("agrega bajo una carpeta (bin) el contenido del directorio /bin\n\n");
    print ("ej: add2cd /home/gus/bin --cdxtras=-dummy\n");
    print ("El agregado (--cdxtras=-dummy) es para simular la escritura\n\n");
    print ("ej: add2cd bin/=/home/gus/bin /compartir/publicar.html --f=on\n");
    print ("sigue los enlaces simbolicos dentro de (/home/gus/bin) y el archivo\n\n");
    print ("ej: add2cd --erase=on\n");
    print ("Borra el CDRW (sólo TOC)\n\n");
    
    exit(0);
}

#SUBRUTINA DE VELOCIDAD y TAMAÑO
sub getSpeed {
	my ($cdrspeed)=@_;
	my $speedflag,$info,$man,$type,@cdrlines,$cdrmin;
	my $cmdline=`$DVDRECORD dev=$CDR_DEVICE -atip 2>/dev/null`;
	@cdrlines=split /\n/,$cmdline;
	foreach(@cdrlines){$l=$_;
	    if($l=~/.*(ATIP info from disk\:).*/i){$info="on";}
	    if($l=~/.*Disk sub type\:(.*)/i){$type=$1;}
	    if($l=~/.*Disk type\:   (.*)/i){$type="$1 $type";}
	    if($l=~/.*Manufacturer\:(.*)/i){$man=$1;}
	    if($l=~/.*speed high\: (.*)/i){$speedflag=$1;}
	    if($l=~/.*lead out\:.*\((.*)\:.*/i){$cdrmin=$1;}
	}#end foreach
#	if ($info ne "on"){print "Inserte un disco válido\n"; exit(1);}
	if ($cdrmin eq "74"){$CDR_SIZE="650";}
	if ($cdrmin eq "75"){$CDR_SIZE="650";}
	if ($cdrmin eq "79"){$CDR_SIZE="700";}
	if ($cdrmin eq "80"){$CDR_SIZE="700";}
	print "Type	:$type\n";
	print "Made by	:$man\n";
	print "CdSpeed	: $speedflag\n";
	print "CdMin	: $cdrmin\n";
	print "Size	: $CDR_SIZE\n";
	if($speedflag eq "8"){
	    if ($cdrspeed > 10){$cdrspeed=10;
	        print "Speed	: 10 (fixed)\n";} 
		else {print "Speed	: $cdrspeed\n";}
		return $cdrspeed;}
	else{
	    print "Speed	: $cdrspeed\n"; return $cdrspeed;}
}

#SUBRUTINA DE DETECCION DE TAMAÑO A GRABAR
sub checkSize(){
	my $size="";
	my ($mkiso)=@_;
	my $cmdline=`$mkiso`;
	@cdrlines=split /\n/,$cmdline;
	foreach(@cdrlines){$l=$_;
        if($l=~/.*extents written \((.*) .*/i){$size=$1;}
	}#end foreach
	print "ESize	: $size MB\n";
	if ($size eq ""){
	print "\n\nMkisofs no devolvió tamaño, revise que los archivos existan.\nY que no haya algún problema que implique borrar el disco\nGENERANDO SALIDA DE ERRORES, ESPERE 5 SEGUNDOS...\n\n";
	system("sleep 5");
	foreach(@cdrlines){print "$_\n";}#end foreach
	exit(1);
	}
	if ($size > $CDR_SIZE) {
	print "Error No van a entrar los datos\n";
	exit(1);
	}
	return $size;
}

#SUBRUTINA DE DETECCION DE TOC
sub getToc(){
	my $toc="off";
	my $cmdline=`$DVDRECORD dev=$CDR_DEVICE -toc 2>/dev/null`;
	@cdrlines=split /\n/,$cmdline;
	foreach(@cdrlines){$l=$_;
        if($l=~/.*(track\:).*/i){$toc="on";}
	}#end foreach
	return $toc;
}
