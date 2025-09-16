/**
 * Aplicación JavaScript para PANAS Real Estate Tokenization
 * Maneja la interfaz de usuario y comunicación con la API
 */

class PanasRealEstateApp {
    constructor() {
        this.apiBaseUrl = '/api';
        this.currentUser = null;
        this.token = localStorage.getItem('token');
        
        this.init();
    }

    /**
     * Inicializar la aplicación
     */
    init() {
        this.setupEventListeners();
        this.checkAuthStatus();
        this.loadProperties();
    }

    /**
     * Configurar event listeners
     */
    setupEventListeners() {
        // Botones de autenticación
        document.getElementById('loginBtn').addEventListener('click', () => this.showLoginModal());
        document.getElementById('registerBtn').addEventListener('click', () => this.showRegisterModal());
        
        // Modales
        document.getElementById('closeLoginModal').addEventListener('click', () => this.hideLoginModal());
        document.getElementById('closeRegisterModal').addEventListener('click', () => this.hideRegisterModal());
        
        // Formularios
        document.getElementById('loginForm').addEventListener('submit', (e) => this.handleLogin(e));
        document.getElementById('registerForm').addEventListener('submit', (e) => this.handleRegister(e));
        
        // Cerrar modales al hacer clic fuera
        document.getElementById('loginModal').addEventListener('click', (e) => {
            if (e.target.id === 'loginModal') this.hideLoginModal();
        });
        document.getElementById('registerModal').addEventListener('click', (e) => {
            if (e.target.id === 'registerModal') this.hideRegisterModal();
        });
    }

    /**
     * Verificar estado de autenticación
     */
    async checkAuthStatus() {
        if (this.token) {
            try {
                const response = await this.apiCall('/users/profile', 'GET');
                if (response.success) {
                    this.currentUser = response.data;
                    this.updateAuthUI();
                } else {
                    this.logout();
                }
            } catch (error) {
                console.error('Error verificando autenticación:', error);
                this.logout();
            }
        }
    }

    /**
     * Actualizar UI de autenticación
     */
    updateAuthUI() {
        const loginBtn = document.getElementById('loginBtn');
        const registerBtn = document.getElementById('registerBtn');
        
        if (this.currentUser) {
            loginBtn.textContent = `Hola, ${this.currentUser.profile.firstName}`;
            loginBtn.onclick = () => this.logout();
            registerBtn.style.display = 'none';
        } else {
            loginBtn.textContent = 'Iniciar Sesión';
            loginBtn.onclick = () => this.showLoginModal();
            registerBtn.style.display = 'inline-block';
        }
    }

    /**
     * Mostrar modal de login
     */
    showLoginModal() {
        document.getElementById('loginModal').classList.remove('hidden');
        document.getElementById('loginModal').classList.add('flex');
    }

    /**
     * Ocultar modal de login
     */
    hideLoginModal() {
        document.getElementById('loginModal').classList.add('hidden');
        document.getElementById('loginModal').classList.remove('flex');
        document.getElementById('loginForm').reset();
    }

    /**
     * Mostrar modal de registro
     */
    showRegisterModal() {
        document.getElementById('registerModal').classList.remove('hidden');
        document.getElementById('registerModal').classList.add('flex');
    }

    /**
     * Ocultar modal de registro
     */
    hideRegisterModal() {
        document.getElementById('registerModal').classList.add('hidden');
        document.getElementById('registerModal').classList.remove('flex');
        document.getElementById('registerForm').reset();
    }

    /**
     * Manejar login
     */
    async handleLogin(e) {
        e.preventDefault();
        
        const email = document.getElementById('loginEmail').value;
        const password = document.getElementById('loginPassword').value;
        
        try {
            const response = await this.apiCall('/users/login', 'POST', {
                email,
                password
            });
            
            if (response.success) {
                this.token = response.data.token;
                this.currentUser = response.data.user;
                localStorage.setItem('token', this.token);
                this.updateAuthUI();
                this.hideLoginModal();
                this.showNotification('Inicio de sesión exitoso', 'success');
            } else {
                this.showNotification(response.error || 'Error en el login', 'error');
            }
        } catch (error) {
            this.showNotification('Error de conexión', 'error');
        }
    }

    /**
     * Manejar registro
     */
    async handleRegister(e) {
        e.preventDefault();
        
        const email = document.getElementById('registerEmail').value;
        const password = document.getElementById('registerPassword').value;
        const firstName = document.getElementById('registerFirstName').value;
        const lastName = document.getElementById('registerLastName').value;
        
        try {
            const response = await this.apiCall('/users/register', 'POST', {
                email,
                password,
                profile: {
                    firstName,
                    lastName
                },
                blockchain: 'algorand' // Por defecto
            });
            
            if (response.success) {
                this.token = response.data.token;
                this.currentUser = response.data.user;
                localStorage.setItem('token', this.token);
                this.updateAuthUI();
                this.hideRegisterModal();
                this.showNotification('Registro exitoso', 'success');
            } else {
                this.showNotification(response.error || 'Error en el registro', 'error');
            }
        } catch (error) {
            this.showNotification('Error de conexión', 'error');
        }
    }

    /**
     * Cerrar sesión
     */
    logout() {
        this.token = null;
        this.currentUser = null;
        localStorage.removeItem('token');
        this.updateAuthUI();
        this.showNotification('Sesión cerrada', 'info');
    }

    /**
     * Cargar propiedades
     */
    async loadProperties() {
        const propertiesGrid = document.getElementById('propertiesGrid');
        propertiesGrid.innerHTML = '<div class="loading"><div class="spinner"></div> Cargando propiedades...</div>';
        
        try {
            const response = await this.apiCall('/properties', 'GET');
            
            if (response.success && response.data.length > 0) {
                this.renderProperties(response.data);
            } else {
                propertiesGrid.innerHTML = '<div class="text-center text-gray-500 py-8">No hay propiedades disponibles</div>';
            }
        } catch (error) {
            console.error('Error cargando propiedades:', error);
            propertiesGrid.innerHTML = '<div class="text-center text-red-500 py-8">Error cargando propiedades</div>';
        }
    }

    /**
     * Renderizar propiedades
     */
    renderProperties(properties) {
        const propertiesGrid = document.getElementById('propertiesGrid');
        
        propertiesGrid.innerHTML = properties.map(property => `
            <div class="property-card">
                <div class="property-image">
                    ${property.images && property.images.length > 0 
                        ? `<img src="${property.images[0]}" alt="${property.title}" class="w-full h-full object-cover">`
                        : '<i class="fas fa-image text-4xl text-gray-400"></i>'
                    }
                </div>
                <div class="property-content">
                    <h4 class="property-title">${property.title}</h4>
                    <div class="property-price">$${property.price.totalValue.toLocaleString()}</div>
                    <div class="property-location">
                        <i class="fas fa-map-marker-alt mr-1"></i>
                        ${property.address.city}, ${property.address.state}
                    </div>
                    <div class="property-tags">
                        <span class="badge badge-primary">${this.getPropertyTypeLabel(property.propertyType)}</span>
                        ${property.tokenization ? 
                            `<span class="blockchain-badge ${property.tokenization.blockchain}">${property.tokenization.blockchain.toUpperCase()}</span>` : 
                            '<span class="tokenization-status draft">Draft</span>'
                        }
                    </div>
                    <div class="mt-4">
                        <button class="btn-primary w-full" onclick="app.viewProperty('${property._id}')">
                            Ver Detalles
                        </button>
                    </div>
                </div>
            </div>
        `).join('');
    }

    /**
     * Obtener etiqueta del tipo de propiedad
     */
    getPropertyTypeLabel(type) {
        const labels = {
            'residential': 'Residencial',
            'commercial': 'Comercial',
            'industrial': 'Industrial',
            'land': 'Terreno',
            'mixed_use': 'Uso Mixto'
        };
        return labels[type] || type;
    }

    /**
     * Ver detalles de propiedad
     */
    viewProperty(propertyId) {
        // Implementar vista de detalles
        this.showNotification('Funcionalidad en desarrollo', 'info');
    }

    /**
     * Realizar llamada a la API
     */
    async apiCall(endpoint, method = 'GET', data = null) {
        const url = `${this.apiBaseUrl}${endpoint}`;
        const options = {
            method,
            headers: {
                'Content-Type': 'application/json',
            }
        };

        if (this.token) {
            options.headers.Authorization = `Bearer ${this.token}`;
        }

        if (data) {
            options.body = JSON.stringify(data);
        }

        const response = await fetch(url, options);
        return await response.json();
    }

    /**
     * Mostrar notificación
     */
    showNotification(message, type = 'info') {
        const notification = document.createElement('div');
        notification.className = `notification ${type}`;
        notification.textContent = message;
        
        document.body.appendChild(notification);
        
        // Mostrar notificación
        setTimeout(() => notification.classList.add('show'), 100);
        
        // Ocultar notificación después de 3 segundos
        setTimeout(() => {
            notification.classList.remove('show');
            setTimeout(() => document.body.removeChild(notification), 300);
        }, 3000);
    }
}

// Inicializar aplicación cuando el DOM esté listo
document.addEventListener('DOMContentLoaded', () => {
    window.app = new PanasRealEstateApp();
});

// Funciones globales para uso en HTML
window.showLoginModal = () => window.app.showLoginModal();
window.showRegisterModal = () => window.app.showRegisterModal();
window.viewProperty = (id) => window.app.viewProperty(id);
