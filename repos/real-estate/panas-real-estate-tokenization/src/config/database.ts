import mongoose from 'mongoose';
import { MONGODB_URI } from './environment';

/**
 * Configuración de conexión a MongoDB
 */
export const connectDatabase = async (): Promise<void> => {
  try {
    const options = {
      maxPoolSize: 10, // Mantener hasta 10 conexiones socket
      serverSelectionTimeoutMS: 5000, // Mantener intentando enviar operaciones por 5 segundos
      socketTimeoutMS: 45000, // Cerrar sockets después de 45 segundos de inactividad
      bufferMaxEntries: 0, // Deshabilitar mongoose buffering
      bufferCommands: false, // Deshabilitar mongoose buffering
    };

    await mongoose.connect(MONGODB_URI, options);
    
    console.log('✅ Conectado a MongoDB exitosamente');
    
    // Eventos de conexión
    mongoose.connection.on('error', (error) => {
      console.error('❌ Error de conexión a MongoDB:', error);
    });

    mongoose.connection.on('disconnected', () => {
      console.warn('⚠️ Desconectado de MongoDB');
    });

    mongoose.connection.on('reconnected', () => {
      console.log('🔄 Reconectado a MongoDB');
    });

  } catch (error) {
    console.error('❌ Error conectando a MongoDB:', error);
    process.exit(1);
  }
};

/**
 * Cerrar conexión a la base de datos
 */
export const disconnectDatabase = async (): Promise<void> => {
  try {
    await mongoose.connection.close();
    console.log('✅ Conexión a MongoDB cerrada');
  } catch (error) {
    console.error('❌ Error cerrando conexión a MongoDB:', error);
  }
};
