package com.example.operion.module.part.dto;

import java.util.UUID;

import lombok.Data;

/** BE-44: {@code PUT /parts/{partId}/photo}, an upload made with purpose PART_PHOTO. */
@Data
public class SetPartPhotoRequest {

    private UUID uploadId;
}
