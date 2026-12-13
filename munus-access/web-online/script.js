document.addEventListener('DOMContentLoaded', function () {
    var element = document.getElementById('scrollIntoView');
    element.scrollIntoView();

    var width =  window.innerWidth; // bekommt die breite vom iframe
    var tableList = document.getElementsByClassName('anmeldeformular'); // holt alle Elemente mit der Klasse anmeldeformular
                                    
    var table = tableList[0]; // das erste (und einzige) Elemente ist unseres
    if ( width > 499 ) {
    table.classList.add('breit'); // ergänze das class='' Attribut, wenn der Bildschirm groß ist
    } 
})