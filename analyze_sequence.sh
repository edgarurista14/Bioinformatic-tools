#!/usr/bin/env bash
#
## @autor: Edgar Gonzalez Urista
## @email: egonzalezu@universidadviu.com
##         edgargonzalezu@gmail.com
#
##  Fecha: 17/12/2026
##  Nombre del proyecto: Sequences analyzer
##  Descripción: Realiza un análisis de secuencias fasta de un directorio con archivos proporcionado como argumento al momento que se
##  inicia el script. Este script realiza mediante un ciclo iterativo FOR la obtención de datos para un informe al usuario, donde
##  se evalúan como puntos de interes: La longitud total de la secuencia, la identificación del nucleótido inicial y final de cada secuencia,
##  el porcentaje de contenido GC, obteniendo dos decimales de precisión y la búsqueda de patrónes de interés, para posible identificación
##  de mutaciones. Para este último punto, se realizarán informes al usuario con los hallazgos encontrados, y si se realizan acciones, así
##  como el despliegue de los cambios realizados. El script tiene intervalos de de descanso para mayor comodidad de lectura a la hora de realizar
##  el análisis, pero puede omitirse y generar un archivo de salida para su posterior lectura. 
##               
##
##  Inicializamos las variables, así como la variable del directorio con el valor de la ruta donde se encuentran los archivos a analizar 
##  que se otorga como primer argumento al momento de que se inicia el script. 

directorio=$1
x=1
tot_seq=0
cont_gc=0

##  Declaraciones de las variables para los colores de texto

ROJO='\e[1;31m'
RESET='\e[0m'

##  Se declaran los patrones de mutacion de interés que serán sometidos a las condicionales, dependiendo
##  si encuentra o no dichos patrónes, realizará una acción de sustitución reportando dicha mutación

##  Este primer patrón es el que será reemplazado por la palabra "Mutation"
patron1="GGGG"
mut="Mutation"

##  Este solo se detectará y reportará si existe
patron2="TTCC"


##  Ciclo FOR para el análisis y búsqueda de patrones de interés en archivos .fasta de un directorio dado, donde se evalúan 
##  los 4 tipos de casos diferentes en los que puede encontrarse uno, ambos o ningún patrón de búsqueda; dependiendo de los casos,
##  reportará el hallazgo de los patrones, si se realiza alguna acción y reportar los cambios, cuántas veces se repite algún patrón,
##  cual es el aminoácido inicial y final, y cual es el porcentaje de Guaninas-Citosinas

for archivo in "$directorio"/sec*.fasta
do
        #  Comando para imprimir la cabecera del archivo y visualizar en qué secuencia nos encontramos
        awk 'NR == 1 {print $0}' $archivo

        #  Obtiene la longitud total de la secuencia y la almacena en una variable
        tot_seq=$(grep -v "^>" $archivo | tr -d "\n" | wc -c)
        echo "La longitud de la secuencia$x es de: $tot_seq nucleotidos"

        sleep 2
#  Identifica el nucleótido inicial y final de cada secuencia y los imprime como mensaje
        echo -n "El primer nucleótido es: "
        awk ' NR==2 { print substr ($0, 1, 1)}' $archivo
        sleep 1
        echo -n "El último nucleótido es: "
        awk 'NR==2 { print substr ($0, length($0), 1)}' $archivo

        sleep 2

        #  Imprime el porcentaje de GC en las secuencias, con precisión a dos decimales, omitiendo los ceros innecesarios gracias a "%g"
        cont_gc=$(grep -v "^>" $archivo | tr -cd "GC" | wc -c)
        echo -n "El porcentaje de contenido GC es de: %"
        echo "scale=4; ($cont_gc / $tot_seq) * 100" | bc | awk '{ printf "%g\n", $1 }'

        sleep 2

        #  Almacena la secuencia como cadena de texto en una variable que será sometida a condicionales con casos de interés 
        sequence=$(awk ' NR == 2 { print $0 }' $archivo)

        #  Condicional que evalúa los 4 casos posibles de búsqueda de las mutaciones proporcionadas anteriormente, imprimirá
        #  en pantalla cuando encuentre o no los patrones declarados, se omiten la información de la ruta completa gracias
        #  a la expansión de parámetros (##*/= corta a partir del último /) solo nos dice en qué archivo se encuentra, silenciando 
        #  la ruta completa, tomada desde la variable archivo.
        #
        #  Se evalúa el primer caso, donde buscamos el patrón que queremos remplazar    
        if  echo "$sequence" | grep -q "$patron1" ;
        then
                #  Se revisa el primer caso donde se condiciona al hallazgo del primer patron, en caso de que lo encuentre
cont_pat1=$( echo "$sequence" | grep -o "$patron1" | wc -l)
                echo "El patron '-$patron1-' existe, se encuentra en ${archivo##*/} y se repite $cont_pat1 veces "

                sleep 2

                #  Encuentra el patrón de interés y realiza un cambio por la palabra 'Mutation', lo imprime en rojo para identificarlo 
                #  y avisa al usuario que realizará el cambio
                echo "Se realizará el cambio del patron -$patron1- por 'Mutation' "
                sleep 1
                echo -e "${sequence//$patron1/${ROJO}${patron1}${RESET}}"

                sleep 2

                #  Realiza el cambio del patrón e imprime los cambios realizados en rojo para identificarlos
                echo -e "${sequence//$patron1/${ROJO}${mut}${RESET}}" 

                sleep 2

                #  Se revisa el caso de que también cumpla con el segundo patrón
                if echo "$sequence" | grep -q "$patron2" ;
                then

                #  Cuenta las veces que aparece el segundo patrón e imprime el hallazgo
                        cont_pat2=$( echo "$sequence" | grep -o "$patron2" | wc -l)
                        echo "El patron '-$patron2-' también existe en ${archivo##*/} y se repite $cont_pat2 veces "
                else
                #  Si no encuentra el segundo patrón pero sí el primero, se imprime lo siguiente
                        echo "El patron '-$patron2-' no existe en el archivo "  
fi

        sleep 2

        #  Se evalua el caso de que no se encuentre el primer patrón pero sí el segundo
        elif echo "$sequence" | grep -q "$patron2" ;
        then

                #  Cuenta las veces que aparece el segundo patrón y reporta los hallazgos
                cont_pat2=$( echo "$sequence" | grep -o "$patron2" | wc -l)
                echo "El patron '-$patron1-' no existe en el archivo "
                echo "El patrón '-$patron2-' existe en ${archivo##*/} y se repite $cont_pat2 veces "

                sleep 2
        else
                #  En caso de que ambos patrones no existan en los archivos, se notifcará al usuario
                echo "El patron '-$patron1-' no existe en el archivo "
                echo "El patron '-$patron2-' no existe en el archivo "
        fi

#  Espaciador para observar en bloques la información, así como el incremento del contador y la finalización del ciclo
echo -e "+      *       +       * \n"   

        ((x+=1));
done
