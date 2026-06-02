class AppStrings {
  AppStrings._();

  // ── App ───────────────────────────────────────────────────────────
  static const String appName = 'Burger King';
  static const String appTagline = 'A la parrilla sabe mejor';

  // ── Onboarding ────────────────────────────────────────────────────
  static const String onboardingTitle1 = '¡Bienvenido a Burger King!';
  static const String onboardingDesc1 =
      'Descubre nuestras deliciosas hamburguesas preparadas a la parrilla con ingredientes frescos.';
  static const String onboardingTitle2 = 'Ordena Fácilmente';
  static const String onboardingDesc2 =
      'Explora nuestro menú, personaliza tu pedido y paga en segundos desde tu celular.';
  static const String onboardingTitle3 = 'Recibe tu Pedido';
  static const String onboardingDesc3 =
      'Recoge en tienda o recibe en tu puerta. ¡Rápido, fresco y delicioso!';
  static const String getStarted = 'Comenzar';
  static const String skip = 'Omitir';
  static const String next = 'Siguiente';

  // ── Auth ──────────────────────────────────────────────────────────
  static const String login = 'Iniciar Sesión';
  static const String register = 'Crear Cuenta';
  static const String logout = 'Cerrar Sesión';
  static const String email = 'Correo electrónico';
  static const String password = 'Contraseña';
  static const String confirmPassword = 'Confirmar Contraseña';
  static const String fullName = 'Nombre completo';
  static const String forgotPassword = '¿Olvidaste tu contraseña?';
  static const String resetPassword = 'Restablecer Contraseña';
  static const String sendResetEmail = 'Enviar enlace de recuperación';
  static const String noAccount = '¿No tienes cuenta?';
  static const String haveAccount = '¿Ya tienes cuenta?';
  static const String resetEmailSent =
      'Se ha enviado un enlace de recuperación a tu correo.';
  static const String welcomeBack = '¡Bienvenido de vuelta!';
  static const String createAccountDesc =
      'Regístrate para empezar a disfrutar.';

  // ── Home / Menu ───────────────────────────────────────────────────
  static const String home = 'Inicio';
  static const String menu = 'Menú';
  static const String featured = 'Destacados';
  static const String categories = 'Categorías';
  static const String seeAll = 'Ver todo';
  static const String searchHint = 'Buscar productos...';
  static const String noProducts = 'No se encontraron productos.';

  // ── Categories ────────────────────────────────────────────────────
  static const String burgers = 'Hamburguesas';
  static const String sides = 'Complementos';
  static const String drinks = 'Bebidas';
  static const String desserts = 'Postres';
  static const String combos = 'Combos';

  // ── Product Detail ────────────────────────────────────────────────
  static const String addToCart = 'Agregar al Carrito';
  static const String quantity = 'Cantidad';
  static const String description = 'Descripción';
  static const String calories = 'calorías';

  // ── Cart ──────────────────────────────────────────────────────────
  static const String cart = 'Carrito';
  static const String emptyCart = 'Tu carrito está vacío';
  static const String emptyCartDesc =
      'Agrega productos deliciosos desde nuestro menú.';
  static const String subtotal = 'Subtotal';
  static const String tax = 'IVA (16%)';
  static const String total = 'Total';
  static const String checkout = 'Proceder al Pago';
  static const String removeItem = 'Eliminar';
  static const String clearCart = 'Vaciar carrito';

  // ── Checkout ──────────────────────────────────────────────────────
  static const String orderSummary = 'Resumen del Pedido';
  static const String deliveryAddress = 'Dirección de entrega';
  static const String paymentMethod = 'Método de pago';
  static const String placeOrder = 'Confirmar Pedido';
  static const String orderPlaced = '¡Pedido Confirmado!';
  static const String orderPlacedDesc =
      'Tu pedido ha sido recibido y está siendo preparado.';

  // ── Orders ────────────────────────────────────────────────────────
  static const String orders = 'Mis Pedidos';
  static const String orderHistory = 'Historial de Pedidos';
  static const String noOrders = 'Aún no tienes pedidos.';
  static const String orderStatus = 'Estado';
  static const String pending = 'Pendiente';
  static const String preparing = 'Preparando';
  static const String ready = 'Listo';
  static const String delivered = 'Entregado';
  static const String cancelled = 'Cancelado';

  // ── Profile ───────────────────────────────────────────────────────
  static const String profile = 'Perfil';
  static const String editProfile = 'Editar Perfil';
  static const String settings = 'Configuración';
  static const String phone = 'Teléfono';
  static const String address = 'Dirección';
  static const String saveChanges = 'Guardar Cambios';
  static const String darkMode = 'Modo Oscuro';
  static const String about = 'Acerca de';
  static const String version = 'Versión 1.0.0';

  // ── Errors ────────────────────────────────────────────────────────
  static const String genericError = 'Ocurrió un error. Intenta de nuevo.';
  static const String networkError = 'Sin conexión a internet.';
  static const String invalidEmail = 'Ingresa un correo válido.';
  static const String weakPassword =
      'La contraseña debe tener al menos 6 caracteres.';
  static const String passwordMismatch = 'Las contraseñas no coinciden.';
  static const String requiredField = 'Este campo es obligatorio.';
  static const String userNotFound = 'No existe una cuenta con este correo.';
  static const String wrongPassword = 'Contraseña incorrecta.';
  static const String emailInUse = 'Este correo ya está registrado.';
  static const String retry = 'Reintentar';
}
