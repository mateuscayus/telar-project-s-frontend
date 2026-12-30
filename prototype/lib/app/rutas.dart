/// Nombres de las rutas. El panel los usa para saber qué pantalla está
/// abierta. En la web también abren una pantalla directo: `#/perfil-voz`.
abstract final class Rutas {
  // Crea tu perfil.
  static const perfil = '/perfil';
  static const perfilModo = '/perfil-modo';
  static const perfilVoz = '/perfil-voz';
  static const perfilChat = '/perfil-chat';
  static const perfilGuardando = '/perfil-guardando';
  static const perfilFotos = '/perfil-fotos';
  static const perfilTusFotos = '/perfil-tus-fotos';
  static const perfilArmando = '/perfil-armando';
  static const perfilVista = '/perfil-vista';
  static const perfilCorregir = '/perfil-corregir';
  static const perfilPublicado = '/perfil-publicado';

  // Revisa tu perfil.
  static const revision = '/revision';
  static const revisionInicio = '/revision-inicio';
  static const revisionAnalizando = '/revision-analizando';
  static const revisionRiesgos = '/revision-riesgos';
  static const revisionCorrigiendo = '/revision-corrigiendo';
  static const revisionProtegido = '/revision-protegido';
  static const revisionAMano = '/revision-a-mano';
  static const revisionRecortar = '/revision-recortar';
  static const revisionDeNuevo = '/revision-de-nuevo';
  static const revisionAjustar = '/revision-ajustar';
  static const revisionPublicado = '/revision-publicado';

  // Mejora tus fotos.
  static const fotos = '/fotos';
  static const fotosElegir = '/fotos-elegir';
  static const fotosTusFotos = '/fotos-tus-fotos';
  static const fotosEnConjunto = '/fotos-en-conjunto';
  static const fotosAnalizando = '/fotos-analizando';
  static const fotosEstilos = '/fotos-estilos';
  static const fotosReferencias = '/fotos-referencias';
  static const fotosTuReferencia = '/fotos-tu-referencia';
  static const fotosDescribir = '/fotos-describir';
  static const fotosEntendiendo = '/fotos-entendiendo';
  static const fotosEntendido = '/fotos-entendido';
  static const fotosPaso = '/fotos-paso';
  static const fotosAplicando = '/fotos-aplicando';
  static const fotosResultado = '/fotos-resultado';
  static const fotosGuardada = '/fotos-guardada';
  static const fotosSinCambios = '/fotos-sin-cambios';
}
