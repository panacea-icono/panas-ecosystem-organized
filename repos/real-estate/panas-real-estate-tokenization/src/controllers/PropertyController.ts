import { Request, Response } from 'express';
import { Property, PropertyFilters, ApiResponse } from '../types';
import PropertyModel from '../models/Property';
import { TokenizationService } from '../services/TokenizationService';

/**
 * Controlador para gestión de propiedades inmobiliarias
 */
export class PropertyController {
  private tokenizationService: TokenizationService;

  constructor() {
    this.tokenizationService = new TokenizationService();
  }

  /**
   * Obtener todas las propiedades con filtros
   */
  getProperties = async (req: Request, res: Response): Promise<void> => {
    try {
      const {
        page = 1,
        limit = 10,
        status,
        propertyType,
        minPrice,
        maxPrice,
        city,
        blockchain,
        sort = 'createdAt',
        order = 'desc'
      } = req.query as PropertyFilters;

      // Construir filtros
      const filters: any = {};
      
      if (status) filters.status = status;
      if (propertyType) filters.propertyType = propertyType;
      if (city) filters['address.city'] = new RegExp(city, 'i');
      if (blockchain) filters['tokenization.blockchain'] = blockchain;
      
      if (minPrice || maxPrice) {
        filters['price.totalValue'] = {};
        if (minPrice) filters['price.totalValue'].$gte = Number(minPrice);
        if (maxPrice) filters['price.totalValue'].$lte = Number(maxPrice);
      }

      // Configurar paginación y ordenamiento
      const skip = (Number(page) - 1) * Number(limit);
      const sortOrder = order === 'desc' ? -1 : 1;
      const sortObj: any = {};
      sortObj[sort] = sortOrder;

      // Ejecutar consulta
      const [properties, total] = await Promise.all([
        PropertyModel.find(filters)
          .populate('owner', 'profile email')
          .sort(sortObj)
          .skip(skip)
          .limit(Number(limit)),
        PropertyModel.countDocuments(filters)
      ]);

      const response: ApiResponse<Property[]> = {
        success: true,
        data: properties,
        pagination: {
          page: Number(page),
          limit: Number(limit),
          total,
          pages: Math.ceil(total / Number(limit))
        }
      };

      res.json(response);
    } catch (error) {
      const response: ApiResponse = {
        success: false,
        error: `Error obteniendo propiedades: ${error}`
      };
      res.status(500).json(response);
    }
  };

  /**
   * Obtener una propiedad por ID
   */
  getPropertyById = async (req: Request, res: Response): Promise<void> => {
    try {
      const { id } = req.params;
      
      const property = await PropertyModel.findById(id)
        .populate('owner', 'profile email');

      if (!property) {
        const response: ApiResponse = {
          success: false,
          error: 'Propiedad no encontrada'
        };
        res.status(404).json(response);
        return;
      }

      const response: ApiResponse<Property> = {
        success: true,
        data: property
      };

      res.json(response);
    } catch (error) {
      const response: ApiResponse = {
        success: false,
        error: `Error obteniendo propiedad: ${error}`
      };
      res.status(500).json(response);
    }
  };

  /**
   * Crear una nueva propiedad
   */
  createProperty = async (req: Request, res: Response): Promise<void> => {
    try {
      const propertyData = req.body;
      propertyData.owner = req.user?.id; // Asumir que el usuario está autenticado

      const property = new PropertyModel(propertyData);
      await property.save();

      const response: ApiResponse<Property> = {
        success: true,
        data: property,
        message: 'Propiedad creada exitosamente'
      };

      res.status(201).json(response);
    } catch (error) {
      const response: ApiResponse = {
        success: false,
        error: `Error creando propiedad: ${error}`
      };
      res.status(400).json(response);
    }
  };

  /**
   * Actualizar una propiedad
   */
  updateProperty = async (req: Request, res: Response): Promise<void> => {
    try {
      const { id } = req.params;
      const updateData = req.body;

      // Verificar que el usuario sea el propietario o admin
      const property = await PropertyModel.findById(id);
      if (!property) {
        const response: ApiResponse = {
          success: false,
          error: 'Propiedad no encontrada'
        };
        res.status(404).json(response);
        return;
      }

      if (property.owner.toString() !== req.user?.id && req.user?.role !== 'admin') {
        const response: ApiResponse = {
          success: false,
          error: 'No autorizado para modificar esta propiedad'
        };
        res.status(403).json(response);
        return;
      }

      const updatedProperty = await PropertyModel.findByIdAndUpdate(
        id,
        updateData,
        { new: true, runValidators: true }
      ).populate('owner', 'profile email');

      const response: ApiResponse<Property> = {
        success: true,
        data: updatedProperty,
        message: 'Propiedad actualizada exitosamente'
      };

      res.json(response);
    } catch (error) {
      const response: ApiResponse = {
        success: false,
        error: `Error actualizando propiedad: ${error}`
      };
      res.status(400).json(response);
    }
  };

  /**
   * Eliminar una propiedad
   */
  deleteProperty = async (req: Request, res: Response): Promise<void> => {
    try {
      const { id } = req.params;

      const property = await PropertyModel.findById(id);
      if (!property) {
        const response: ApiResponse = {
          success: false,
          error: 'Propiedad no encontrada'
        };
        res.status(404).json(response);
        return;
      }

      if (property.owner.toString() !== req.user?.id && req.user?.role !== 'admin') {
        const response: ApiResponse = {
          success: false,
          error: 'No autorizado para eliminar esta propiedad'
        };
        res.status(403).json(response);
        return;
      }

      await PropertyModel.findByIdAndDelete(id);

      const response: ApiResponse = {
        success: true,
        message: 'Propiedad eliminada exitosamente'
      };

      res.json(response);
    } catch (error) {
      const response: ApiResponse = {
        success: false,
        error: `Error eliminando propiedad: ${error}`
      };
      res.status(500).json(response);
    }
  };

  /**
   * Tokenizar una propiedad
   */
  tokenizeProperty = async (req: Request, res: Response): Promise<void> => {
    try {
      const { id } = req.params;
      const { blockchain } = req.body;

      if (!blockchain || !['algorand', 'ton'].includes(blockchain)) {
        const response: ApiResponse = {
          success: false,
          error: 'Blockchain debe ser "algorand" o "ton"'
        };
        res.status(400).json(response);
        return;
      }

      const result = await this.tokenizationService.tokenizeProperty(id, blockchain);

      const response: ApiResponse = {
        success: true,
        data: result,
        message: 'Propiedad tokenizada exitosamente'
      };

      res.json(response);
    } catch (error) {
      const response: ApiResponse = {
        success: false,
        error: `Error tokenizando propiedad: ${error}`
      };
      res.status(400).json(response);
    }
  };

  /**
   * Obtener información de tokenización de una propiedad
   */
  getTokenizationInfo = async (req: Request, res: Response): Promise<void> => {
    try {
      const { id } = req.params;

      const tokenizationInfo = await this.tokenizationService.getTokenizationInfo(id);

      if (!tokenizationInfo) {
        const response: ApiResponse = {
          success: false,
          error: 'La propiedad no está tokenizada'
        };
        res.status(404).json(response);
        return;
      }

      const response: ApiResponse = {
        success: true,
        data: tokenizationInfo
      };

      res.json(response);
    } catch (error) {
      const response: ApiResponse = {
        success: false,
        error: `Error obteniendo información de tokenización: ${error}`
      };
      res.status(500).json(response);
    }
  };

  /**
   * Obtener historial de transacciones de una propiedad
   */
  getTransactionHistory = async (req: Request, res: Response): Promise<void> => {
    try {
      const { id } = req.params;
      const { limit = 50 } = req.query;

      const transactions = await this.tokenizationService.getTransactionHistory(
        id,
        Number(limit)
      );

      const response: ApiResponse = {
        success: true,
        data: transactions
      };

      res.json(response);
    } catch (error) {
      const response: ApiResponse = {
        success: false,
        error: `Error obteniendo historial de transacciones: ${error}`
      };
      res.status(500).json(response);
    }
  };
}
