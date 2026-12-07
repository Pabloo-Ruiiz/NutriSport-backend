package com.nutrisport.comun.config;

import org.mapstruct.MapperConfig;
import org.mapstruct.MappingConstants;
import org.mapstruct.ReportingPolicy;

/**
 * Configuración común de todos los mappers de MapStruct ({@code @Mapper(config = MapStructConfig.class)}).
 * <ul>
 *   <li>{@code componentModel = spring}: cada mapper se genera como bean de Spring y se inyecta por constructor.</li>
 *   <li>{@code unmappedTargetPolicy = ERROR}: un campo de destino sin mapear rompe la compilación.</li>
 * </ul>
 * Va aquí y no como opción del compilador ({@code -Amapstruct.defaultComponentModel}) porque javac avisa de
 * que nadie reconoce esa opción cuando compila fuentes sin ningún {@code @Mapper} (los tests, por ejemplo).
 */
@MapperConfig(componentModel = MappingConstants.ComponentModel.SPRING,
        unmappedTargetPolicy = ReportingPolicy.ERROR)
public interface MapStructConfig {
}
